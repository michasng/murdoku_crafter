import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/solver/index.dart';
import 'package:murdoku_crafter/src/visualization/index.dart';

import '../create_test_puzzle.dart';

Set<CellPosition> _cellsOfColumn(int column) => {
  for (var row = 0; row < 4; row++) CellPosition(column: column, row: row),
};

void main() {
  group('SolverReplayController', () {
    final puzzle = createTestPuzzle(id: '1', name: 'Villa');
    final personIds = [for (final person in puzzle.persons) person.id];
    final firstPerson = puzzle.persons.first;
    const topLeft = CellPosition(column: 0, row: 0);

    SolverStep step(
      String description,
      Map<int, Set<CellPosition>> optionsByPersonId, {
      SolverStepKind kind = SolverStepKind.deduction,
      int? personId,
      Set<CellPosition> cells = const {},
      Map<int, Set<CellPosition>> excludedCellsByPersonId = const {},
    }) => SolverStep(
      kind: kind,
      personId: personId,
      cells: cells,
      excludedCellsByPersonId: excludedCellsByPersonId,
      title: [TextSegment.plain(description)],
      subtitle: const [],
      optionsByPersonId: optionsByPersonId,
    );

    final steps = [
      step('Erster Schritt', {
        for (final (index, id) in personIds.indexed) id: _cellsOfColumn(index),
      }),
      step(
        'Zweiter Schritt',
        {
          for (final (index, id) in personIds.indexed)
            id: index == 0 ? {topLeft} : _cellsOfColumn(index),
        },
        kind: SolverStepKind.placement,
        personId: firstPerson.id,
      ),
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
      expect(controller.blockedCells, isEmpty);
      expect(controller.candidateMarks, isEmpty);
      expect(controller.highlightedCells, isEmpty);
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

    test('given a deduction narrows a person to one cell, then the person is '
        'not placed yet, does not block cells, and appears as a candidate '
        'mark', () {
      final ruledOut = _cellsOfColumn(0).difference({topLeft});
      final controller = createController([
        step(
          'Ausschluss',
          {
            for (final (index, id) in personIds.indexed)
              id: index == 0 ? {topLeft} : _cellsOfColumn(index),
          },
          personId: firstPerson.id,
          cells: ruledOut,
        ),
      ]);

      expect(controller.placements, isEmpty);
      expect(controller.blockedCells, isEmpty);
      expect(controller.candidateMarks, {
        topLeft: [firstPerson],
      });
      expect(controller.highlightedCells, ruledOut);
    });

    test('given a placement step for a person, then the person is placed, '
        'blocks their row and column, and stays placed on later steps', () {
      final secondPerson = puzzle.persons[1];
      final optionsWithFirstNarrowed = {
        for (final (index, id) in personIds.indexed)
          id: index == 0 ? {topLeft} : _cellsOfColumn(index),
      };
      final controller = createController([
        step('Ausschluss', optionsWithFirstNarrowed, personId: firstPerson.id),
        step(
          'Platzierung',
          optionsWithFirstNarrowed,
          kind: SolverStepKind.placement,
          personId: firstPerson.id,
        ),
        step(
          'Weiterer Ausschluss',
          optionsWithFirstNarrowed,
          personId: secondPerson.id,
        ),
      ]);

      controller.selectStep(1);

      expect(controller.placements, {topLeft: firstPerson});
      expect(controller.blockedCells, {
        const CellPosition(column: 1, row: 0),
        const CellPosition(column: 2, row: 0),
        const CellPosition(column: 3, row: 0),
        ..._cellsOfColumn(0).difference({topLeft}),
      });
      expect(controller.candidateMarks, isEmpty);

      controller.selectStep(2);

      expect(controller.placements, {topLeft: firstPerson});
      expect(controller.blockedCells, {
        const CellPosition(column: 1, row: 0),
        const CellPosition(column: 2, row: 0),
        const CellPosition(column: 3, row: 0),
        ..._cellsOfColumn(0).difference({topLeft}),
      });
      expect(controller.candidateMarks, {
        for (final cell in _cellsOfColumn(1)) cell: [secondPerson],
      });
    });

    test('given a guess step for a person, then the person is placed, '
        'blocks their row and column, and stays placed on later steps', () {
      final secondPerson = puzzle.persons[1];
      final optionsAfterGuess = {
        for (final (index, id) in personIds.indexed)
          id: index == 0 ? {topLeft} : _cellsOfColumn(index),
      };
      final controller = createController([
        step(
          'Annahme',
          optionsAfterGuess,
          kind: SolverStepKind.guess,
          personId: firstPerson.id,
        ),
        step('Folgeschritt', optionsAfterGuess, personId: secondPerson.id),
      ]);

      expect(controller.placements, {topLeft: firstPerson});
      expect(controller.blockedCells, {
        const CellPosition(column: 1, row: 0),
        const CellPosition(column: 2, row: 0),
        const CellPosition(column: 3, row: 0),
        ..._cellsOfColumn(0).difference({topLeft}),
      });
      expect(controller.candidateMarks, isEmpty);

      controller.selectStep(1);

      expect(controller.placements, {topLeft: firstPerson});
      expect(controller.blockedCells, {
        const CellPosition(column: 1, row: 0),
        const CellPosition(column: 2, row: 0),
        const CellPosition(column: 3, row: 0),
        ..._cellsOfColumn(0).difference({topLeft}),
      });
    });

    test('given cells nobody unplaced can be on, then exclusion marks stay '
        'consistent before and after a person is placed', () {
      final options = {
        for (final (index, id) in personIds.indexed)
          id: index == 0
              ? {topLeft}
              : _cellsOfColumn(index)
                    .difference({const CellPosition(column: 1, row: 1)}),
      };
      final controller = createController([
        step('Ausschluss', options, personId: firstPerson.id),
        step(
          'Platzierung',
          options,
          kind: SolverStepKind.placement,
          personId: firstPerson.id,
        ),
      ]);

      expect(controller.exclusionMarks, {
        ..._cellsOfColumn(0).difference({topLeft}),
        const CellPosition(column: 1, row: 1),
      });

      controller.selectStep(1);

      expect(controller.exclusionMarks, {
        const CellPosition(column: 1, row: 1),
      });
    });

    test('given the step\'s person is unplaced, then its remaining cells '
        'are its candidate marks only', () {
      final secondPerson = puzzle.persons[1];
      final controller = createController([
        step('Schritt', {
          for (final (index, id) in personIds.indexed)
            id: _cellsOfColumn(index),
        }, personId: secondPerson.id),
      ]);

      expect(controller.candidateMarks, {
        for (final cell in _cellsOfColumn(1)) cell: [secondPerson],
      });
    });

    test('given the step\'s person is placed, then there are no candidate '
        'marks', () {
      final controller = createController([
        step(
          'Platzierung',
          {
            for (final (index, id) in personIds.indexed)
              id: index == 0 ? {topLeft} : _cellsOfColumn(index),
          },
          kind: SolverStepKind.placement,
          personId: firstPerson.id,
        ),
      ]);

      expect(controller.candidateMarks, isEmpty);
    });

    test('given a step ruled out cells, then they are highlighted', () {
      final controller = createController([
        step('Schritt', const {}, cells: {topLeft}),
      ]);

      expect(controller.highlightedCells, {topLeft});
    });

    test('given a multi-person deduction step, then the union of excluded '
        'cells is highlighted, exclusion marks are accurate, and candidate '
        'marks are omitted while single-person steps keep candidate '
        'marks', () {
      final secondPerson = puzzle.persons[1];
      const cellA = CellPosition(column: 0, row: 1);
      const cellB = CellPosition(column: 1, row: 2);
      final multiPersonOptions = {
        for (final (index, id) in personIds.indexed)
          id: switch (index) {
            0 => _cellsOfColumn(0).difference({cellA}),
            1 => _cellsOfColumn(1).difference({cellB}),
            _ => _cellsOfColumn(index),
          },
      };
      final controller = createController([
        step(
          'Mehrpersonen-Ausschluss',
          multiPersonOptions,
          excludedCellsByPersonId: {
            firstPerson.id: {cellA},
            secondPerson.id: {cellB},
          },
        ),
        step(
          'Einzelpersonen-Ausschluss',
          multiPersonOptions,
          personId: secondPerson.id,
          cells: {cellB},
          excludedCellsByPersonId: {
            secondPerson.id: {cellB},
          },
        ),
      ]);

      expect(controller.highlightedCells, {cellA, cellB});
      expect(controller.exclusionMarks, {cellA, cellB});
      expect(controller.candidateMarks, isEmpty);

      controller.selectStep(1);

      expect(controller.highlightedCells, {cellB});
      expect(controller.candidateMarks, {
        for (final cell in _cellsOfColumn(1).difference({cellB}))
          cell: [secondPerson],
      });
    });
  });
}
