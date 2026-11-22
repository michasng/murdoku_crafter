import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/solver/index.dart';
import 'package:murdoku_maker/src/visualization/index.dart';

import '../create_test_puzzle.dart';
import 'wait_fake.dart';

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
      ruleName: 'Regel',
      characterId: null,
      cells: const {},
      description: description,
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

    late WaitFake waitFake;

    setUp(() => waitFake = WaitFake());

    SolverReplayController createController(List<SolverStep> steps) =>
        SolverReplayController(
          puzzle: puzzle,
          result: SolverResult(
            status: SolverStatus.unique,
            solutions: const [],
            steps: steps,
          ),
          wait: waitFake.wait,
        );

    test('given steps, then the first step is shown before playing', () {
      final controller = createController(steps);

      expect(controller.currentStep, steps.first);
      expect(controller.stepNumber, 1);
      expect(controller.isFinished, isFalse);
    });

    test('given no steps, then the replay is finished at once', () async {
      final controller = createController(const []);

      await controller.play();

      expect(controller.currentStep, isNull);
      expect(controller.isFinished, isTrue);
      expect(waitFake.requestedDurations, isEmpty);
    });

    test('when playing, then each step follows after a wait and the replay '
        'stops at the last step', () async {
      final controller = createController(steps);

      final playing = controller.play();
      await waitFake.elapseUntilNextWait();

      expect(controller.currentStep, steps[1]);
      expect(controller.isFinished, isFalse);

      waitFake.elapse();
      await playing;

      expect(controller.currentStep, steps.last);
      expect(controller.stepNumber, 3);
      expect(controller.isFinished, isTrue);
      expect(waitFake.requestedDurations, hasLength(2));
    });

    test('when the speed is changed, then the next wait uses it', () async {
      final controller = createController(steps);
      final playing = controller.play();

      controller.changeSpeed(ReplaySpeed.fast);
      await waitFake.elapseUntilNextWait();
      waitFake.elapse();
      await playing;

      expect(controller.speed, ReplaySpeed.fast);
      expect(waitFake.requestedDurations, [
        ReplaySpeed.normal.stepDuration,
        ReplaySpeed.fast.stepDuration,
      ]);
    });

    test('given a character with one cell left, then it is placed and the '
        'cells nobody can be on are marked', () async {
      final controller = createController(steps);
      final playing = controller.play();

      await waitFake.elapseUntilNextWait();

      expect(controller.placements, {topLeft: firstCharacter});
      expect(
        controller.exclusionMarks,
        _cellsOfColumn(0).difference({topLeft}),
      );
      controller.dispose();
      waitFake.elapse();
      await playing;
    });

    test('when disposed while waiting, then playing stops', () async {
      final controller = createController(steps);
      final playing = controller.play();

      controller.dispose();
      waitFake.elapse();
      await playing;

      expect(controller.currentStep, steps.first);
    });
  });
}
