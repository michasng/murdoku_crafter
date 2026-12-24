import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

import '../create_test_puzzle.dart';
import '../solver/build_test_puzzle.dart';

Puzzle puzzleWhoseMurdererIsAnton(Clue antonsClue) => buildTestPuzzle(
  roomRows: ['aab', 'aab', 'ccc'],
  characters: [anton(antonsClue), bianka(inRowClue(2)), otto],
);

double _dialogWidth(WidgetTester tester) => tester
    .getSize(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(Material),
          )
          .first,
    )
    .width;

void main() {
  group('VerificationResultDialog', () {
    const wideWidthPixels = 1200.0;
    const solution = Solution({
      antonId: CellPosition(column: 1, row: 1),
      biankaId: CellPosition(column: 2, row: 2),
      ottoId: CellPosition(column: 0, row: 0),
    });
    const otherSolution = Solution({
      antonId: CellPosition(column: 0, row: 1),
      biankaId: CellPosition(column: 2, row: 2),
      ottoId: CellPosition(column: 1, row: 0),
    });

    testWidgets('given a narrow window, when shown, then the content fits', (
      tester,
    ) async {
      const narrowWidthPixels = 400.0;
      tester.view
        ..physicalSize = const Size(narrowWidthPixels, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: VerificationResultDialog(
            puzzle: puzzleWhoseMurdererIsAnton(inRowClue(1)),
            report: const VerificationReport(
              result: SolverResult(
                status: SolverStatus.unique,
                solutions: [solution],
                steps: [],
                difficulty: 12,
              ),
            ),
            createReplayController: (puzzle, result) =>
                throw UnimplementedError(),
            onSave: () async {},
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final mapSize = tester.getSize(find.byType(PuzzleGridView));
      expect(mapSize.width, lessThanOrEqualTo(narrowWidthPixels));
      expect(mapSize.width, mapSize.height);
    });

    testWidgets(
      'given a wide window with one solution, when shown, then the dialog '
      'sizes to the solution grid instead of stretching full width',
      (tester) async {
        tester.view
          ..physicalSize = const Size(wideWidthPixels, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            home: VerificationResultDialog(
              puzzle: puzzleWhoseMurdererIsAnton(inRowClue(1)),
              report: const VerificationReport(
                result: SolverResult(
                  status: SolverStatus.unique,
                  solutions: [solution],
                  steps: [],
                ),
              ),
              createReplayController: (puzzle, result) =>
                  throw UnimplementedError(),
              onSave: () async {},
            ),
          ),
        );

        expect(_dialogWidth(tester), lessThan(700));
        expect(
          tester.getSize(find.byType(PuzzleGridView)),
          const Size(320, 320),
        );
      },
    );

    testWidgets(
      'given a wide window with two solutions, when shown, then the dialog '
      'sizes to both wrapped solution grids instead of stretching full width',
      (tester) async {
        tester.view
          ..physicalSize = const Size(wideWidthPixels, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            home: VerificationResultDialog(
              puzzle: createTestPuzzle(id: 'a', name: 'Fall'),
              report: const VerificationReport(
                result: SolverResult(
                  status: SolverStatus.multiple,
                  solutions: [solution, otherSolution],
                  steps: [],
                ),
              ),
              createReplayController: (puzzle, result) =>
                  throw UnimplementedError(),
              onSave: () async {},
            ),
          ),
        );

        expect(_dialogWidth(tester), inInclusiveRange(652, 800));
      },
    );

    testWidgets(
      'given an intermediate window with two solutions, when shown, then the '
      'dialog constrains its width to the single wrapped column',
      (tester) async {
        tester.view
          ..physicalSize = const Size(700, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            home: VerificationResultDialog(
              puzzle: createTestPuzzle(id: 'a', name: 'Fall'),
              report: const VerificationReport(
                result: SolverResult(
                  status: SolverStatus.multiple,
                  solutions: [solution, otherSolution],
                  steps: [],
                ),
              ),
              createReplayController: (puzzle, result) =>
                  throw UnimplementedError(),
              onSave: () async {},
            ),
          ),
        );

        expect(_dialogWidth(tester), lessThan(500));
        final gridViews = find.byType(PuzzleGridView);
        expect(gridViews, findsNWidgets(2));
        expect(tester.getSize(gridViews.first), const Size(320, 320));
        expect(
          tester.getTopLeft(gridViews.first).dx,
          tester.getTopLeft(gridViews.last).dx,
        );
      },
    );

    testWidgets(
      'given a unique solution, when the murderer has no clue conditions, '
      'then they are named with their pronoun',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: VerificationResultDialog(
              puzzle: puzzleWhoseMurdererIsAnton(Clue.none),
              report: const VerificationReport(
                result: SolverResult(
                  status: SolverStatus.unique,
                  solutions: [solution],
                  steps: [],
                ),
              ),
              createReplayController: (puzzle, result) =>
                  throw UnimplementedError(),
              onSave: () async {},
            ),
          ),
        );

        expect(find.text('Der Mörder ist Anton (Er).'), findsOneWidget);
      },
    );

    testWidgets(
      'given a unique solution, when the murderer has clue conditions, '
      'then they are named by name alone',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: VerificationResultDialog(
              puzzle: puzzleWhoseMurdererIsAnton(inRowClue(1)),
              report: const VerificationReport(
                result: SolverResult(
                  status: SolverStatus.unique,
                  solutions: [solution],
                  steps: [],
                ),
              ),
              createReplayController: (puzzle, result) =>
                  throw UnimplementedError(),
              onSave: () async {},
            ),
          ),
        );

        expect(find.text('Der Mörder ist Anton.'), findsOneWidget);
      },
    );

    testWidgets('given a unique solution without assumptions and a difficulty, '
        'then the summary shows both', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: VerificationResultDialog(
            puzzle: puzzleWhoseMurdererIsAnton(inRowClue(1)),
            report: const VerificationReport(
              result: SolverResult(
                status: SolverStatus.unique,
                solutions: [solution],
                steps: [
                  SolverStep(
                    kind: SolverStepKind.placement,
                    characterId: antonId,
                    cells: {},
                    title: [TextSegment.plain('Anton ist platziert')],
                    subtitle: [TextSegment.plain('Ein Feld bleibt.')],
                    optionsByCharacterId: {},
                  ),
                ],
                difficulty: 12,
              ),
            ),
            createReplayController: (puzzle, result) =>
                throw UnimplementedError(),
            onSave: () async {},
          ),
        ),
      );

      expect(find.text('Ohne Annahmen lösbar'), findsOneWidget);
      expect(find.text('Schwierigkeit: 12'), findsOneWidget);
    });

    testWidgets(
      'given a unique solution requiring assumptions and no difficulty, '
      'then the summary shows assumptions required without difficulty',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: VerificationResultDialog(
              puzzle: puzzleWhoseMurdererIsAnton(inRowClue(1)),
              report: const VerificationReport(
                result: SolverResult(
                  status: SolverStatus.unique,
                  solutions: [solution],
                  steps: [
                    SolverStep(
                      kind: SolverStepKind.hypothesis,
                      characterId: antonId,
                      cells: {},
                      title: [TextSegment.plain('Annahme')],
                      subtitle: [TextSegment.plain('Widerspruch.')],
                      optionsByCharacterId: {},
                    ),
                  ],
                ),
              ),
              createReplayController: (puzzle, result) =>
                  throw UnimplementedError(),
              onSave: () async {},
            ),
          ),
        );

        expect(find.text('Erfordert Annahmen'), findsOneWidget);
        expect(find.textContaining('Schwierigkeit'), findsNothing);
      },
    );

    testWidgets(
      'given a non-unique solution, then no assumption or difficulty summary '
      'is shown',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: VerificationResultDialog(
              puzzle: createTestPuzzle(id: 'a', name: 'Fall'),
              report: const VerificationReport(
                result: SolverResult(
                  status: SolverStatus.multiple,
                  solutions: [solution, otherSolution],
                  steps: [],
                  difficulty: 5,
                ),
              ),
              createReplayController: (puzzle, result) =>
                  throw UnimplementedError(),
              onSave: () async {},
            ),
          ),
        );

        expect(find.text('Ohne Annahmen lösbar'), findsNothing);
        expect(find.text('Erfordert Annahmen'), findsNothing);
        expect(find.textContaining('Schwierigkeit'), findsNothing);
      },
    );
  });
}
