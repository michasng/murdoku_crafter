import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/editor/index.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

import '../create_test_puzzle.dart';
import '../solver/puzzle_solver_stub.dart';

void main() {
  group('SolutionPreviewStatusHeader', () {
    late PuzzleSolverStub solver;
    late SolutionPreviewController preview;

    setUp(() {
      solver = PuzzleSolverStub();
      preview = SolutionPreviewController(
        solver: solver.solve,
        puzzle: createTestPuzzle(id: '1', name: 'Villa'),
      );
    });

    tearDown(() => preview.dispose());

    Future<void> pumpHeader(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 380,
              child: SolutionPreviewStatusHeader(preview: preview),
            ),
          ),
        ),
      );
    }

    group('when solving is in progress', () {
      testWidgets('shows computing labels and spinner', (tester) async {
        solver.pendingResult = Completer();
        preview.start();

        await pumpHeader(tester);

        expect(find.text('Wird geprüft …'), findsOneWidget);
        expect(find.text('Suche nach Lösungen'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      });
    });

    group('given a unique solution', () {
      testWidgets('shows deduced summary and difficulty when no assumptions '
          'were required', (tester) async {
        solver.result = const SolverResult(
          status: SolverStatus.unique,
          solutions: [],
          steps: [],
          difficulty: 12,
        );
        preview.start();
        await tester.pump();

        await pumpHeader(tester);

        expect(find.text('Eindeutig lösbar'), findsOneWidget);
        expect(find.text('Ohne Annahmen · Schwierigkeit 12'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsNothing);
      });

      testWidgets(
        'shows assumptions summary and difficulty when hypothesized',
        (tester) async {
          solver.result = const SolverResult(
            status: SolverStatus.unique,
            solutions: [],
            steps: [
              SolverStep(
                kind: SolverStepKind.hypothesis,
                title: [],
                subtitle: [],
                personId: null,
                cells: {},
                optionsByPersonId: {},
              ),
            ],
            difficulty: 42,
          );
          preview.start();
          await tester.pump();

          await pumpHeader(tester);

          expect(find.text('Eindeutig lösbar'), findsOneWidget);
          expect(
            find.text('Erfordert Annahmen · Schwierigkeit 42'),
            findsOneWidget,
          );
        },
      );
    });

    group('given multiple solutions', () {
      testWidgets('shows multiple solutions status', (tester) async {
        solver.result = const SolverResult(
          status: SolverStatus.multiple,
          solutions: [],
          steps: [],
        );
        preview.start();
        await tester.pump();

        await pumpHeader(tester);

        expect(find.text('Mehrere Lösungen'), findsOneWidget);
        expect(find.text('Noch nicht eindeutig'), findsOneWidget);
      });
    });

    group('given no solution', () {
      testWidgets('shows impossible status', (tester) async {
        solver.result = const SolverResult(
          status: SolverStatus.none,
          solutions: [],
          steps: [],
        );
        preview.start();
        await tester.pump();

        await pumpHeader(tester);

        expect(find.text('Keine Lösung'), findsOneWidget);
        expect(find.text('Widerspruch in den Hinweisen'), findsOneWidget);
      });
    });

    group('when preview states change', () {
      testWidgets('keeps identical height across all states', (tester) async {
        final heights = <double>[];

        solver.pendingResult = Completer();
        preview.start();
        await pumpHeader(tester);
        heights.add(
          tester.getSize(find.byType(SolutionPreviewStatusHeader)).height,
        );

        for (final result in const [
          SolverResult(
            status: SolverStatus.unique,
            solutions: [],
            steps: [],
            difficulty: 7,
          ),
          SolverResult(status: SolverStatus.multiple, solutions: [], steps: []),
          SolverResult(status: SolverStatus.none, solutions: [], steps: []),
        ]) {
          preview.dispose();
          solver = PuzzleSolverStub()..result = result;
          preview = SolutionPreviewController(
            solver: solver.solve,
            puzzle: createTestPuzzle(id: '1', name: 'Villa'),
          )..start();
          await tester.pump();
          await pumpHeader(tester);
          heights.add(
            tester.getSize(find.byType(SolutionPreviewStatusHeader)).height,
          );
        }

        expect(heights.toSet(), hasLength(1));
      });
    });
  });
}
