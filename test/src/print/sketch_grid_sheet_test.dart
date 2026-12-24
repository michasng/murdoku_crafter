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

    group('when showing one puzzle', () {
      testWidgets('shows ordinal and name above the grid', (tester) async {
        await showSheet(tester, [(ordinal: 1, puzzle: puzzle)]);

        expect(find.text('1. Villa'), findsOneWidget);
        expect(
          tester.getBottomLeft(find.text('1. Villa')).dy,
          lessThanOrEqualTo(tester.getTopLeft(gridFinder()).dy),
        );
      });
    });

    group('when showing four puzzles', () {
      testWidgets('arranges them in a 2x2 grid with their own ordinals', (
        tester,
      ) async {
        await showSheet(tester, [
          for (var ordinal = 1; ordinal <= 4; ordinal++)
            (ordinal: ordinal, puzzle: puzzle.copyWith(name: 'P$ordinal')),
        ]);

        expect(gridFinder(), findsNWidgets(4));
        final first = tester.getTopLeft(find.text('1. P1'));
        final second = tester.getTopLeft(find.text('2. P2'));
        final third = tester.getTopLeft(find.text('3. P3'));
        final fourth = tester.getTopLeft(find.text('4. P4'));
        expect(second.dy, first.dy);
        expect(second.dx, greaterThan(first.dx));
        expect(third.dx, first.dx);
        expect(third.dy, greaterThan(first.dy));
        expect(fourth, Offset(second.dx, third.dy));
      });
    });
  });
}
