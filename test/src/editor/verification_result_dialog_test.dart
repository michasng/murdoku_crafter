import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/editor/index.dart';
import 'package:murdoku_maker/src/solver/index.dart';

import '../create_test_puzzle.dart';

const _narrowWidthPixels = 400.0;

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
  });
}
