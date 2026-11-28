import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import '../solver/index.dart';

/// Lets the user pick any of a solver result's steps to see the puzzle's map
/// after it.
final class SolverReplayController extends ChangeNotifier {
  /// Creates a replay of [result]'s steps on [puzzle], with the first step
  /// selected.
  SolverReplayController({required this.puzzle, required this.result});

  /// The solved puzzle.
  final Puzzle puzzle;

  /// What the solver found, including the steps replayed.
  final SolverResult result;

  int _selectedIndex = 0;

  /// The zero-based index of the step shown.
  int get selectedIndex => _selectedIndex;

  /// The step shown, or `null` if there are no steps.
  SolverStep? get currentStep => result.steps.elementAtOrNull(_selectedIndex);

  /// The characters placed at or before the step shown, by their cell.
  Map<CellPosition, Character> get placements {
    final placedIds = _placedCharacterIds;
    return {
      for (final character in puzzle.characters)
        if (placedIds.contains(character.id))
          ?_optionsOf(character).singleOrNull: character,
    };
  }

  /// The cells sharing a row or column with a placed character.
  Set<CellPosition> get blockedCells =>
      findBlockedCells(puzzle, placements.keys.toSet());

  /// The occupiable cells, neither blocked nor placed, that no unplaced
  /// character can be on after the step shown.
  Set<CellPosition> get exclusionMarks {
    final step = currentStep;
    if (step == null) return const {};
    final placedCharacterIds = {
      for (final character in placements.values) character.id,
    };
    final possibleCells = {
      for (final MapEntry(key: characterId, value: cells)
          in step.optionsByCharacterId.entries)
        if (!placedCharacterIds.contains(characterId)) ...cells,
    };
    final unavailableCells = {...blockedCells, ...placements.keys};
    return {
      for (final position in puzzle.positions)
        if (_isOccupiable(puzzle.cellAt(position)) &&
            !possibleCells.contains(position) &&
            !unavailableCells.contains(position))
          position,
    };
  }

  /// The step's character as a candidate on each cell it can still be on,
  /// or nothing if that character is placed.
  Map<CellPosition, List<Character>> get candidateMarks {
    final characterId = currentStep?.characterId;
    final character = puzzle.characters
        .where((character) => character.id == characterId)
        .firstOrNull;
    if (character == null || _placedCharacterIds.contains(character.id)) {
      return const {};
    }
    return {
      for (final position in _optionsOf(character)) position: [character],
    };
  }

  /// The cells the step shown ruled out.
  Set<CellPosition> get highlightedCells => currentStep?.cells ?? const {};

  /// Shows the step at [index] of the result's steps.
  void selectStep(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  Set<int> get _placedCharacterIds {
    if (currentStep == null) return const {};
    final ids = <int>{};
    for (var index = 0; index <= _selectedIndex; index++) {
      final step = result.steps[index];
      final characterId = step.characterId;
      if (characterId == null) continue;
      if (step.kind == SolverStepKind.placement ||
          step.kind == SolverStepKind.guess) {
        ids.add(characterId);
      } else if (step.kind == SolverStepKind.undo) {
        ids.remove(characterId);
      }
    }
    return ids;
  }

  Set<CellPosition> _optionsOf(Character character) =>
      currentStep?.optionsByCharacterId[character.id] ?? const {};

  bool _isOccupiable(Cell cell) =>
      !cell.isEmpty && (cell.objectType?.isOccupiable ?? true);
}
