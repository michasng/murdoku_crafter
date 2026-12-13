import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

import '../create_test_puzzle.dart';
import '../solver/build_test_puzzle.dart';

const _narrowWidthPixels = 400.0;

/// The test puzzle's solution: Anton and the victim alone in the top left
/// room, making Anton the murderer.
const _solution = Solution({
  antonId: CellPosition(column: 1, row: 1),
  biankaId: CellPosition(column: 2, row: 2),
  ottoId: CellPosition(column: 0, row: 0),
});

Puzzle puzzleWhoseMurdererIsAnton(Clue antonsClue) => buildTestPuzzle(
  roomRows: ['aab', 'aab', 'ccc'],
  characters: [anton(antonsClue), bianka(inRowClue(2)), otto],
);

void main() {
  group('VerificationResultDialog', () {
    testWidgets('given a narrow window, when shown, then the content fits', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(_narrowWidthPixels, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: VerificationResultDialog(
            puzzle: createTestPuzzle(id: 'a', name: 'Fall'),
            report: const VerificationReport(
              result: SolverResult(
                status: SolverStatus.multiple,
                solutions: [Solution({})],
                steps: [],
              ),
              differsFromDraft: false,
            ),
            createReplayController: (puzzle, result) =>
                throw UnimplementedError(),
            onSave: () async {},
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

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
                  solutions: [_solution],
                  steps: [],
                ),
                differsFromDraft: false,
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
                  solutions: [_solution],
                  steps: [],
                ),
                differsFromDraft: false,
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
  });
}
