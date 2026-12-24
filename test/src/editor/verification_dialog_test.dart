import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

import '../create_test_puzzle.dart';
import '../domain/name_source_fake.dart';
import '../persistence/puzzle_repository_fake.dart';
import '../solver/puzzle_solver_stub.dart';

void main() {
  group('VerificationDialog', () {
    const topLeft = CellPosition(column: 0, row: 0);
    late PuzzleSolverStub solver;
    late PuzzleEditorController controller;

    setUp(() {
      solver = PuzzleSolverStub();
      controller = PuzzleEditorController(
        repository: PuzzleRepositoryFake(),
        solver: solver.solve,
        skinPicker: SkinPicker(
          random: Random(1),
          skins: const [Skin.defaultSkin, Skin('alex')],
        ),
        nameGenerator: PersonNameGenerator(
          random: Random(1),
          nameSource: const NameSourceFake(),
        ),
        puzzle: createTestPuzzle(id: '1', name: 'Villa'),
      );
    });

    tearDown(() => controller.dispose());

    Future<void> showDialogWidget(
      WidgetTester tester, {
      Size size = const Size(800, 900),
    }) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: VerificationDialog(
            controller: controller,
            createReplayController: (puzzle, result) =>
                throw UnimplementedError(),
            onSave: () async {},
          ),
        ),
      );
    }

    group('given searching progress', () {
      testWidgets(
        'shows the search phase, live placements, and hides the placed-person '
        'counter',
        (tester) async {
          final pendingResult = solver.pendingResult = Completer();
          final person = controller.puzzle.persons.first;
          unawaited(controller.verifyPuzzle());
          await showDialogWidget(tester);

          solver.progressCallbacks.single?.call(
            SolverProgress(
              phase: SolverPhase.searching,
              positionsByPersonId: {person.id: topLeft},
            ),
          );
          await tester.pump();

          expect(find.text('Suche nach Lösungen…'), findsOneWidget);
          expect(find.textContaining('Personen platziert'), findsNothing);
          final gridView = tester.widget<PuzzleGridView>(
            find.byType(PuzzleGridView),
          );
          expect(gridView.placements, {topLeft: person});

          pendingResult.complete(null);
          await tester.pump();
        },
      );
    });

    group('given solution-path progress', () {
      testWidgets(
        'shows the solution-path phase, placed-person counter, and updated '
        'live placements',
        (tester) async {
          const secondCell = CellPosition(column: 1, row: 1);
          final pendingResult = solver.pendingResult = Completer();
          final [first, second, ..._] = controller.puzzle.persons;
          unawaited(controller.verifyPuzzle());
          await showDialogWidget(tester);

          solver.progressCallbacks.single?.call(
            SolverProgress(
              phase: SolverPhase.buildingSolutionPath,
              positionsByPersonId: {first.id: topLeft, second.id: secondCell},
              placedPersonCount: 2,
              totalPersonCount: controller.puzzle.persons.length,
            ),
          );
          await tester.pump();

          expect(find.text('Erstelle Lösungsweg…'), findsOneWidget);
          expect(
            find.text(
              '2 / ${controller.puzzle.persons.length} Personen platziert',
            ),
            findsOneWidget,
          );
          final gridView = tester.widget<PuzzleGridView>(
            find.byType(PuzzleGridView),
          );
          expect(gridView.placements, {topLeft: first, secondCell: second});

          pendingResult.complete(null);
          await tester.pump();
        },
      );
    });

    group('given a narrow window while verifying', () {
      testWidgets('fits the dialog content without overflow', (tester) async {
        final pendingResult = solver.pendingResult = Completer();
        unawaited(controller.verifyPuzzle());
        await showDialogWidget(tester, size: const Size(400, 900));

        expect(tester.takeException(), isNull);

        pendingResult.complete(null);
        await tester.pump();
      });
    });
  });
}
