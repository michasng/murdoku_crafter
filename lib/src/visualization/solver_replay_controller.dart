import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import '../solver/index.dart';
import 'replay_speed.dart';
import 'wait.dart';

/// Replays a solver result's steps one after another on a puzzle's map.
final class SolverReplayController extends ChangeNotifier {
  /// Creates a replay of [result]'s steps on [puzzle] that shows each step
  /// for as long as [wait] takes.
  SolverReplayController({
    required this.puzzle,
    required this.result,
    required this.wait,
  });

  /// The solved puzzle.
  final Puzzle puzzle;

  /// What the solver found, including the steps replayed.
  final SolverResult result;

  /// Waits between two steps.
  final Wait wait;

  int _stepIndex = 0;
  ReplaySpeed _speed = ReplaySpeed.normal;
  bool _isDisposed = false;

  /// How fast the steps follow each other.
  ReplaySpeed get speed => _speed;

  /// The step shown, or `null` if there are no steps.
  SolverStep? get currentStep => result.steps.elementAtOrNull(_stepIndex);

  /// The one-based number of the step shown.
  int get stepNumber => _stepIndex + 1;

  /// The number of steps replayed.
  int get stepCount => result.steps.length;

  /// Whether the last step is shown.
  bool get isFinished => _stepIndex >= stepCount - 1;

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
      for (var row = 0; row < puzzle.rowCount; row++)
        for (var column = 0; column < puzzle.columnCount; column++)
          if (CellPosition(column: column, row: row) case final position
              when _isOccupiable(puzzle.cellAt(position)) &&
                  !possibleCells.contains(position))
            position,
    };
  }

  /// Shows the following steps one after another until the last one.
  Future<void> play() async {
    while (!isFinished) {
      await wait(_speed.stepDuration);
      if (_isDisposed) return;
      _stepIndex++;
      notifyListeners();
    }
  }

  /// Changes how fast the following steps are shown.
  void changeSpeed(ReplaySpeed speed) {
    _speed = speed;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  Set<CellPosition> _optionsOf(Character character) =>
      currentStep?.optionsByCharacterId[character.id] ?? const {};

  bool _isOccupiable(Cell cell) =>
      !cell.isEmpty && (cell.objectType?.isOccupiable ?? true);
}
