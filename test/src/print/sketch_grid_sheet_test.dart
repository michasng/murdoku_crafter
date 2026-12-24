import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/print/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import '../create_test_puzzle.dart';

void main() {
  group('SketchGridSheet', () {
    final puzzle = createTestPuzzle(id: '1', name: 'Villa');

    Future<void> showSheet(
      WidgetTester tester,
      List<({int ordinal, Puzzle puzzle})> entries,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(
        PuzzleSheet.widthPoints,
        PuzzleSheet.heightPoints,
      );
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(AppColorScheme.terracottaSand),
          home: Scaffold(body: SketchGridSheet(entries: entries)),
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder gridFinder() => find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter != null,
    );

    group('when showing four puzzles', () {
      testWidgets('shows a grid per puzzle with its own ordinal', (
        tester,
      ) async {
        await showSheet(tester, [
          for (var ordinal = 1; ordinal <= 4; ordinal++)
            (ordinal: ordinal, puzzle: puzzle.copyWith(name: 'P$ordinal')),
        ]);

        expect(gridFinder(), findsNWidgets(4));
        for (var ordinal = 1; ordinal <= 4; ordinal++) {
          expect(find.text('$ordinal. P$ordinal'), findsOneWidget);
        }
      });
    });
  });
}
