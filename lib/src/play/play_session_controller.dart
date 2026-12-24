import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import '../solver/find_correct_person_ids.dart';
import 'compute_play_cursor_preview.dart';
import 'person_verdict.dart';
import 'submission_result.dart';
import 'tap/index.dart';
import 'tool/index.dart';

final class PlaySessionController extends ChangeNotifier {
  PlaySessionController({required this.puzzle})
    : _selectedTool = _initialToolFor(puzzle);

  final Puzzle puzzle;

  PlayTool _selectedTool;
  final _positionsByPersonId = <int, CellPosition>{};
  final _candidatePersonIdsByPosition = <CellPosition, Set<int>>{};
  final _manualExclusionMarks = <CellPosition>{};
  SubmissionResult? _submissionResult;

  static PlayTool _initialToolFor(Puzzle puzzle) {
    final firstPerson = puzzle.persons.firstOrNull;
    if (firstPerson == null) return const ExclusionTool();
    return PlayPersonTool(firstPerson.id);
  }

  PlayTool get selectedTool => _selectedTool;

  Map<CellPosition, Person> get placements => {
    for (final person in puzzle.persons)
      ?_positionsByPersonId[person.id]: person,
  };

  Map<CellPosition, List<Person>> get candidateMarks => {
    for (final MapEntry(key: position, value: personIds)
        in _candidatePersonIdsByPosition.entries)
      position: [
        for (final person in puzzle.persons)
          if (personIds.contains(person.id)) person,
      ],
  };

  Set<CellPosition> get blockedCells => _findBlockedCells();

  Set<CellPosition> get exclusionMarks {
    final blockedCells = _findBlockedCells();
    final occupiedCells = _positionsByPersonId.values.toSet();
    return {
      for (final position in _manualExclusionMarks)
        if (!blockedCells.contains(position) &&
            !occupiedCells.contains(position))
          position,
    };
  }

  SubmissionResult? get submissionResult => _submissionResult;

  bool get canSubmit =>
      _submissionResult == null &&
      puzzle.solution != null &&
      puzzle.persons.every(
        (person) => _positionsByPersonId.containsKey(person.id),
      );

  void selectTool(PlayTool tool) {
    if (tool == _selectedTool) return;
    _selectedTool = tool;
    notifyListeners();
  }

  void tapCell(CellPosition position) {
    final effects = decidePlayTap(
      tool: _selectedTool,
      position: position,
      puzzle: puzzle,
      positionsByPersonId: _positionsByPersonId,
      candidatePersonIdsByPosition: _candidatePersonIdsByPosition,
      manualExclusionMarks: _manualExclusionMarks,
      isSubmitted: _submissionResult != null,
    );
    if (effects.isEmpty) return;
    _applyTapEffects(effects, position);
    notifyListeners();
  }

  void holdCell(CellPosition position) {
    if (_submissionResult != null) return;
    if (_selectedTool case PlayPersonTool(:final personId)) {
      _place(personId, position);
    }
  }

  CursorPreview cursorPreviewAt(CellPosition position) =>
      computePlayCursorPreview(
        tool: _selectedTool,
        position: position,
        puzzle: puzzle,
        positionsByPersonId: _positionsByPersonId,
        candidatePersonIdsByPosition: _candidatePersonIdsByPosition,
        manualExclusionMarks: _manualExclusionMarks,
        isSubmitted: _submissionResult != null,
      );

  // Reuses the solver's checks so verdicts agree with what counts as correct.
  void submit() {
    if (!canSubmit) return;
    final correctPersonIds = findCorrectPersonIds(puzzle, _positionsByPersonId);
    final verdicts = [
      for (final person in puzzle.persons)
        PersonVerdict(
          person: person,
          isCorrect: correctPersonIds.contains(person.id),
        ),
    ];
    final isCorrect = verdicts.every((verdict) => verdict.isCorrect);
    _submissionResult = SubmissionResult(
      verdicts: verdicts,
      murderer: isCorrect
          ? findMurderer(puzzle, Solution(_positionsByPersonId))
          : null,
    );
    notifyListeners();
  }

  void keepTrying() {
    if (_submissionResult == null) return;
    _submissionResult = null;
    notifyListeners();
  }

  void startOver() {
    _selectedTool = _initialToolFor(puzzle);
    _positionsByPersonId.clear();
    _candidatePersonIdsByPosition.clear();
    _manualExclusionMarks.clear();
    _submissionResult = null;
    notifyListeners();
  }

  void _applyTapEffects(List<PlayTapEffect> effects, CellPosition position) {
    for (final effect in effects) {
      switch (effect) {
        case AddCandidateMark(:final personId):
          _candidatePersonIdsByPosition
              .putIfAbsent(position, () => {})
              .add(personId);
        case RemoveCandidateMark(:final personId):
          final personIds = _candidatePersonIdsByPosition[position];
          if (personIds == null) continue;
          personIds.remove(personId);
          if (personIds.isEmpty) {
            _candidatePersonIdsByPosition.remove(position);
          }
        case AddExclusionMark():
          _manualExclusionMarks.add(position);
        case RemoveExclusionMark():
          _manualExclusionMarks.remove(position);
        case RemovePlacement(:final personId):
          _positionsByPersonId.remove(personId);
      }
    }
  }

  void _place(int personId, CellPosition position) {
    if (!_isStandable(position)) return;
    if (_positionsByPersonId[personId] == position) return;
    final otherPositions = {
      for (final MapEntry(key: placedId, value: placed)
          in _positionsByPersonId.entries)
        if (placedId != personId) placed,
    };
    if (otherPositions.contains(position)) return;
    if (findBlockedCells(puzzle, otherPositions).contains(position)) return;
    _positionsByPersonId[personId] = position;
    final clearedCells = {
      position,
      ...findBlockedCells(puzzle, {position}),
    };
    _candidatePersonIdsByPosition.removeWhere(
      (marked, _) => clearedCells.contains(marked),
    );
    notifyListeners();
  }

  bool _isStandable(CellPosition position) {
    final cell = puzzle.cellAt(position);
    return !cell.isEmpty && (cell.objectType?.isOccupiable ?? true);
  }

  Set<CellPosition> _findBlockedCells() =>
      findBlockedCells(puzzle, _positionsByPersonId.values.toSet());
}
