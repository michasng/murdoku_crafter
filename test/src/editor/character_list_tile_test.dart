import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import '../create_test_puzzle.dart';

void main() {
  group('CharacterListTile', () {
    late Puzzle puzzle;
    late Character suspect;

    setUp(() {
      puzzle = createTestPuzzle(id: '1', name: 'Villa');
      suspect = puzzle.characters.firstWhere(
        (character) => !character.isVictim,
      );
    });

    Future<ThemeData> pumpTile(
      WidgetTester tester, {
      int? candidateCount,
      bool murderer = false,
      bool previewVisible = true,
    }) async {
      final theme = buildTheme(AppColorScheme.terracottaSand);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: SizedBox(
              width: 380,
              child: CharacterListTile(
                character: suspect,
                characters: puzzle.characters,
                previewVisible: previewVisible,
                candidateCount: candidateCount,
                murderer: murderer,
                onPreviewToggled: () {},
                onEdited: () {},
                onClueTapped: () {},
              ),
            ),
          ),
        ),
      );
      return theme;
    }

    group('given no candidate count', () {
      testWidgets('hides candidate pill and murderer icon', (tester) async {
        await pumpTile(tester);

        expect(find.text('0'), findsNothing);
        expect(find.text('1'), findsNothing);
        expect(find.byTooltip('Mörder'), findsNothing);
      });
    });

    group('given a candidate count', () {
      testWidgets('shows zero in error color', (tester) async {
        final theme = await pumpTile(tester, candidateCount: 0);

        final countText = tester.widget<Text>(find.text('0'));
        expect(countText.style?.color, theme.colorScheme.error);
        expect(find.byTooltip('Mörder'), findsNothing);
      });

      testWidgets('shows one in a distinct positive color', (tester) async {
        final theme = await pumpTile(tester, candidateCount: 1);

        final countText = tester.widget<Text>(find.text('1'));
        final color = countText.style?.color;
        expect(color, isNotNull);
        expect(color, isNot(theme.colorScheme.error));
        expect(color, isNot(theme.colorScheme.onSurfaceVariant));
        expect(find.byTooltip('Mörder'), findsNothing);
      });

      testWidgets('shows multiple candidates in neutral color', (tester) async {
        final theme = await pumpTile(tester, candidateCount: 5);

        final countText = tester.widget<Text>(find.text('5'));
        expect(countText.style?.color, theme.colorScheme.onSurfaceVariant);
        expect(find.byTooltip('Mörder'), findsNothing);
      });
    });

    group('when identified as the murderer', () {
      testWidgets('includes murderer icon in the pill', (tester) async {
        await pumpTile(tester, candidateCount: 1, murderer: true);

        expect(find.text('1'), findsOneWidget);
        expect(find.byTooltip('Mörder'), findsOneWidget);
      });
    });

    group('when preview states change', () {
      testWidgets('keeps tile height stable', (tester) async {
        final heights = <double>[];

        for (final (count, murderer) in [
          (null, false),
          (0, false),
          (1, false),
          (1, true),
          (12, false),
        ]) {
          await pumpTile(tester, candidateCount: count, murderer: murderer);
          heights.add(tester.getSize(find.byType(CharacterListTile)).height);
        }

        expect(heights.toSet(), hasLength(1));
      });
    });
  });
}
