import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import '../solver/find_correct_character_ids.dart';
import 'character_verdict.dart';
import 'compute_play_cursor_preview.dart';
import 'submission_result.dart';
import 'tap/index.dart';
import 'tool/index.dart';

final class PlaySessionController extends ChangeNotifier {
  PlaySessionController({required this.puzzle})
    : _selectedTool = _initialToolFor(puzzle);

  final Puzzle puzzle;

  PlayTool _selectedTool;
  final _positionsByCharacterId = <int, CellPosition>{};
  final _candidateCharacterIdsByPosition = <CellPosition, Set<int>>{};
  final _manualExclusionMarks = <CellPosition>{};
  SubmissionResult? _submissionResult;

  static PlayTool _initialToolFor(Puzzle puzzle) {
    final firstCharacter = puzzle.characters.firstOrNull;
    if (firstCharacter == null) return const ExclusionTool();
    return PlayCharacterTool(firstCharacter.id);
  }

  PlayTool get selectedTool => _selectedTool;

  Map<CellPosition, Character> get placements => {
    for (final character in puzzle.characters)
      ?_positionsByCharacterId[character.id]: character,
  };

  Map<CellPosition, List<Character>> get candidateMarks => {
    for (final MapEntry(key: position, value: characterIds)
        in _candidateCharacterIdsByPosition.entries)
      position: [
        for (final character in puzzle.characters)
          if (characterIds.contains(character.id)) character,
      ],
  };

  Set<CellPosition> get blockedCells => _findBlockedCells();

  Set<CellPosition> get exclusionMarks {
    final blockedCells = _findBlockedCells();
    final occupiedCells = _positionsByCharacterId.values.toSet();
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
      puzzle.characters.every(
        (character) => _positionsByCharacterId.containsKey(character.id),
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
      positionsByCharacterId: _positionsByCharacterId,
      candidateCharacterIdsByPosition: _candidateCharacterIdsByPosition,
      manualExclusionMarks: _manualExclusionMarks,
      isSubmitted: _submissionResult != null,
    );
    if (effects.isEmpty) return;
    _applyTapEffects(effects, position);
    notifyListeners();
  }

  void holdCell(CellPosition position) {
    if (_submissionResult != null) return;
    if (_selectedTool case PlayCharacterTool(:final characterId)) {
      _place(characterId, position);
    }
  }

  CursorPreview cursorPreviewAt(CellPosition position) =>
      computePlayCursorPreview(
        tool: _selectedTool,
        position: position,
        puzzle: puzzle,
        positionsByCharacterId: _positionsByCharacterId,
        candidateCharacterIdsByPosition: _candidateCharacterIdsByPosition,
        manualExclusionMarks: _manualExclusionMarks,
        isSubmitted: _submissionResult != null,
      );

  // Reuses the solver's checks so verdicts agree with what counts as correct.
  void submit() {
    if (!canSubmit) return;
    final correctCharacterIds = findCorrectCharacterIds(
      puzzle,
      _positionsByCharacterId,
    );
    final verdicts = [
      for (final character in puzzle.characters)
        CharacterVerdict(
          character: character,
          isCorrect: correctCharacterIds.contains(character.id),
        ),
    ];
    final isCorrect = verdicts.every((verdict) => verdict.isCorrect);
    _submissionResult = SubmissionResult(
      verdicts: verdicts,
      murderer: isCorrect
          ? findMurderer(puzzle, Solution(_positionsByCharacterId))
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
    _positionsByCharacterId.clear();
    _candidateCharacterIdsByPosition.clear();
    _manualExclusionMarks.clear();
    _submissionResult = null;
    notifyListeners();
  }

  void _applyTapEffects(List<PlayTapEffect> effects, CellPosition position) {
    for (final effect in effects) {
      switch (effect) {
        case AddCandidateMark(:final characterId):
          _candidateCharacterIdsByPosition
              .putIfAbsent(position, () => {})
              .add(characterId);
        case RemoveCandidateMark(:final characterId):
          final characterIds = _candidateCharacterIdsByPosition[position];
          if (characterIds == null) continue;
          characterIds.remove(characterId);
          if (characterIds.isEmpty) {
            _candidateCharacterIdsByPosition.remove(position);
          }
        case AddExclusionMark():
          _manualExclusionMarks.add(position);
        case RemoveExclusionMark():
          _manualExclusionMarks.remove(position);
        case RemovePlacement(:final characterId):
          _positionsByCharacterId.remove(characterId);
      }
    }
  }

  void _place(int characterId, CellPosition position) {
    if (!_isStandable(position)) return;
    if (_positionsByCharacterId[characterId] == position) return;
    final otherPositions = {
      for (final MapEntry(key: placedId, value: placed)
          in _positionsByCharacterId.entries)
        if (placedId != characterId) placed,
    };
    if (otherPositions.contains(position)) return;
    if (findBlockedCells(puzzle, otherPositions).contains(position)) return;
    _positionsByCharacterId[characterId] = position;
    final clearedCells = {
      position,
      ...findBlockedCells(puzzle, {position}),
    };
    _candidateCharacterIdsByPosition.removeWhere(
      (marked, _) => clearedCells.contains(marked),
    );
    notifyListeners();
  }

  bool _isStandable(CellPosition position) {
    final cell = puzzle.cellAt(position);
    return !cell.isEmpty && (cell.objectType?.isOccupiable ?? true);
  }

  Set<CellPosition> _findBlockedCells() =>
      findBlockedCells(puzzle, _positionsByCharacterId.values.toSet());
}
