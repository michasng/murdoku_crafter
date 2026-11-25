import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import '../solver/find_correct_character_ids.dart';
import 'character_verdict.dart';
import 'submission_result.dart';
import 'tool/index.dart';

/// Holds the progress of one game: the selected tool, candidate marks,
/// manual exclusion marks, placements and the submission result; blocked
/// cells follow from the placements.
final class PlaySessionController extends ChangeNotifier {
  /// Creates a fresh game of [puzzle].
  PlaySessionController({required this.puzzle})
    : _selectedTool = _initialToolFor(puzzle);

  /// The puzzle being played.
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

  /// What tapping or holding a cell does.
  PlayTool get selectedTool => _selectedTool;

  /// The placed characters, by their cell.
  Map<CellPosition, Character> get placements => {
    for (final character in puzzle.characters)
      ?_positionsByCharacterId[character.id]: character,
  };

  /// The characters marked as candidates, by cell, in cast order.
  Map<CellPosition, List<Character>> get candidateMarks => {
    for (final MapEntry(key: position, value: characterIds)
        in _candidateCharacterIdsByPosition.entries)
      position: [
        for (final character in puzzle.characters)
          if (characterIds.contains(character.id)) character,
      ],
  };

  /// The cells sharing a row or column with a placed character.
  Set<CellPosition> get blockedCells => _findBlockedCells();

  /// The manual exclusion marks that are neither blocked nor occupied.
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

  /// The result of the last submission; `null` while the player is still
  /// placing characters.
  SubmissionResult? get submissionResult => _submissionResult;

  /// Whether every character is placed and the map can be submitted.
  bool get canSubmit =>
      _submissionResult == null &&
      puzzle.solution != null &&
      puzzle.characters.every(
        (character) => _positionsByCharacterId.containsKey(character.id),
      );

  /// Selects [tool] for tapping and holding cells.
  void selectTool(PlayTool tool) {
    if (tool == _selectedTool) return;
    _selectedTool = tool;
    notifyListeners();
  }

  /// Applies the selected tool to the cell at [position]: toggles a
  /// candidate mark or an exclusion mark, or erases.
  void tapCell(CellPosition position) {
    if (_submissionResult != null) return;
    if (puzzle.cellAt(position).isEmpty) return;
    if (_findBlockedCells().contains(position)) return;
    switch (_selectedTool) {
      case PlayCharacterTool(:final characterId):
        _toggleCandidateMark(characterId, position);
      case ExclusionTool():
        _toggleExclusionMark(position);
      case PlayEraserTool():
        _erase(position);
    }
  }

  /// Places the selected character on the cell at [position], moving it
  /// from any other cell; refused where it cannot stand.
  void holdCell(CellPosition position) {
    if (_submissionResult != null) return;
    if (_selectedTool case PlayCharacterTool(:final characterId)) {
      _place(characterId, position);
    }
  }

  /// Checks every placement against the conditions the solver uses; ignored
  /// unless [canSubmit].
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

  /// Clears the submission result, keeping the placements.
  void keepTrying() {
    if (_submissionResult == null) return;
    _submissionResult = null;
    notifyListeners();
  }

  /// Discards all progress, as in a fresh game.
  void startOver() {
    _selectedTool = _initialToolFor(puzzle);
    _positionsByCharacterId.clear();
    _candidateCharacterIdsByPosition.clear();
    _manualExclusionMarks.clear();
    _submissionResult = null;
    notifyListeners();
  }

  void _toggleCandidateMark(int characterId, CellPosition position) {
    if (!_isStandable(position)) return;
    if (_positionsByCharacterId.containsValue(position)) return;
    final characterIds = _candidateCharacterIdsByPosition.putIfAbsent(
      position,
      () => {},
    );
    if (!characterIds.remove(characterId)) characterIds.add(characterId);
    if (characterIds.isEmpty) {
      _candidateCharacterIdsByPosition.remove(position);
    }
    notifyListeners();
  }

  void _toggleExclusionMark(CellPosition position) {
    if (_positionsByCharacterId.containsValue(position)) return;
    if (!_manualExclusionMarks.remove(position)) {
      _manualExclusionMarks.add(position);
    }
    notifyListeners();
  }

  void _erase(CellPosition position) {
    final hadPlacement = _positionsByCharacterId.containsValue(position);
    _positionsByCharacterId.removeWhere((_, placed) => placed == position);
    final hadExclusionMark = _manualExclusionMarks.remove(position);
    if (!hadPlacement && !hadExclusionMark) return;
    notifyListeners();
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
