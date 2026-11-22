import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_maker/src/map/index.dart';
import 'package:murdoku_maker/src/print/index.dart';
import 'package:murdoku_maker/src/theme/index.dart';

import '../create_test_puzzle.dart';

void main() {
  group('PuzzleSheet', () {
    final puzzle = createTestPuzzle(id: '1', name: 'Villa');

    Future<void> showSheet(WidgetTester tester, {AppPalette? palette}) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(palette ?? AppPalette.terracottaSand),
          home: Scaffold(body: PuzzleSheet(puzzle: puzzle)),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the puzzle name and an empty map', (tester) async {
      await showSheet(tester);

      final map = tester.widget<MapView>(find.byType(MapView));
      expect(find.text('Villa'), findsOneWidget);
      expect(map.puzzle, puzzle);
      expect(map.placements, isEmpty);
      expect(map.candidateMarks, isEmpty);
      expect(map.exclusionMarks, isEmpty);
      expect(map.blockedCells, isEmpty);
    });

    testWidgets('given two palettes, then the title follows the text color', (
      tester,
    ) async {
      for (final palette in [AppPalette.terracottaSand, AppPalette.sageOat]) {
        await showSheet(tester, palette: palette);

        final title = tester.widget<Text>(find.text('Villa'));
        expect(title.style?.color, palette.text);
      }
    });
  });
}
