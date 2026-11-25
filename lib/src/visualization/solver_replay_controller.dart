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

  /// The characters with only one cell left after the step shown, by that
  /// cell.
  Map<CellPosition, Character> get placements => {
    for (final character in puzzle.characters)
      ?_optionsOf(character).singleOrNull: character,
  };

  /// The map's cells that no character can be on after the step shown.
  Set<CellPosition> get exclusionMarks {
    final step = currentStep;
    if (step == null) return const {};
    final possibleCells = step.optionsByCharacterId.values.flattened.toSet();
    return {
      for (final position in puzzle.positions)
        if (_isOccupiable(puzzle.cellAt(position)) &&
            !possibleCells.contains(position))
          position,
    };
  }

  /// Shows the step at [index] of the result's steps.
  void selectStep(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  Set<CellPosition> _optionsOf(Character character) =>
      currentStep?.optionsByCharacterId[character.id] ?? const {};

  bool _isOccupiable(Cell cell) =>
      !cell.isEmpty && (cell.objectType?.isOccupiable ?? true);
}
