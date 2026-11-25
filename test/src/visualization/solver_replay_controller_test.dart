import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/solver/index.dart';
import 'package:murdoku_maker/src/visualization/index.dart';

import '../create_test_puzzle.dart';

Set<CellPosition> _cellsOfColumn(int column) => {
  for (var row = 0; row < 4; row++) CellPosition(column: column, row: row),
};

void main() {
  group('SolverReplayController', () {
    final puzzle = createTestPuzzle(id: '1', name: 'Villa');
    final characterIds = [
      for (final character in puzzle.characters) character.id,
    ];
    final firstCharacter = puzzle.characters.first;
    const topLeft = CellPosition(column: 0, row: 0);

    SolverStep step(
      String description,
      Map<int, Set<CellPosition>> optionsByCharacterId,
    ) => SolverStep(
      kind: SolverStepKind.deduction,
      characterId: null,
      cells: const {},
      title: [TextSegment.plain(description)],
      subtitle: const [],
      optionsByCharacterId: optionsByCharacterId,
    );

    final steps = [
      step('Erster Schritt', {
        for (final (index, id) in characterIds.indexed)
          id: _cellsOfColumn(index),
      }),
      step('Zweiter Schritt', {
        for (final (index, id) in characterIds.indexed)
          id: index == 0 ? {topLeft} : _cellsOfColumn(index),
      }),
      step('Dritter Schritt', const {}),
    ];

    SolverReplayController createController(List<SolverStep> steps) =>
        SolverReplayController(
          puzzle: puzzle,
          result: SolverResult(
            status: SolverStatus.unique,
            solutions: const [],
            steps: steps,
          ),
        );

    test('given steps, then the first step is selected', () {
      final controller = createController(steps);

      expect(controller.currentStep, steps.first);
      expect(controller.selectedIndex, 0);
    });

    test('given no steps, then no step is selected', () {
      final controller = createController(const []);

      expect(controller.currentStep, isNull);
      expect(controller.placements, isEmpty);
      expect(controller.exclusionMarks, isEmpty);
    });

    test('when a step is selected, then it is the current step and '
        'listeners are notified', () {
      final controller = createController(steps);
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.selectStep(2);

      expect(controller.currentStep, steps.last);
      expect(controller.selectedIndex, 2);
      expect(notifications, 1);
    });

    test('given a character with one cell left, then it is placed and the '
        'cells nobody can be on are marked', () {
      final controller = createController(steps);

      controller.selectStep(1);

      expect(controller.placements, {topLeft: firstCharacter});
      expect(
        controller.exclusionMarks,
        _cellsOfColumn(0).difference({topLeft}),
      );
    });
  });
}
