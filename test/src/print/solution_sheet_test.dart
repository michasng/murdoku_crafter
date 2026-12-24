import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/print/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import '../create_test_puzzle.dart';

void main() {
  group('SolutionSheet', () {
    setUpAll(() async {
      final fontLoader = FontLoader(pixelFontFamily);
      fontLoader.addFont(rootBundle.load('assets/fonts/Jersey10-Regular.ttf'));
      await fontLoader.load();
    });
    Puzzle createSolvedPuzzle(
      String name, {
      required Gender murdererGender,
      String murdererName = 'Anna',
    }) => createTestPuzzle(id: name, name: name).copyWith(
      characters: [
        Character(
          id: 0,
          name: murdererName,
          gender: murdererGender,
          skin: Skin.defaultSkin,
          isVictim: false,
        ),
        Character(
          id: 1,
          name: 'Cora',
          gender: Gender.woman,
          skin: Skin.defaultSkin,
          isVictim: true,
        ),
      ],
      solution: () => const Solution({
        0: CellPosition(column: 0, row: 0),
        1: CellPosition(column: 1, row: 1),
      }),
    );

    Future<void> showSheet(
      WidgetTester tester,
      List<SolutionSheetEntry> entries, {
      bool first = false,
    }) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(
        PuzzleSheet.widthPoints,
        PuzzleSheet.heightPoints,
      );
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(AppColorScheme.terracottaSand),
          home: Scaffold(
            body: SolutionSheet(entries: entries, first: first),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final man = createSolvedPuzzle('Villa', murdererGender: Gender.man);
    final woman = createSolvedPuzzle(
      'Schloss',
      murdererGender: Gender.woman,
      murdererName: 'Berta',
    );

    group('given the first solution sheet', () {
      testWidgets('shows the title', (tester) async {
        await showSheet(tester, [(ordinal: 1, puzzle: man)], first: true);

        expect(find.text('Lösungen'), findsOneWidget);
      });
    });

    group('given a subsequent solution sheet', () {
      testWidgets('shows no title', (tester) async {
        await showSheet(tester, [(ordinal: 3, puzzle: man)]);

        expect(find.text('Lösungen'), findsNothing);
      });
    });

    group('given a male murderer', () {
      testWidgets('shows ordinal, name and the masculine label', (
        tester,
      ) async {
        await showSheet(tester, [(ordinal: 1, puzzle: man)]);

        expect(find.text('1. Villa'), findsOneWidget);
        expect(find.text('Mörder: Anna'), findsOneWidget);
      });
    });

    group('given a female murderer', () {
      testWidgets('shows the feminine label', (tester) async {
        await showSheet(tester, [(ordinal: 2, puzzle: woman)]);

        expect(find.text('2. Schloss'), findsOneWidget);
        expect(find.text('Mörderin: Berta'), findsOneWidget);
      });
    });

    group('given one solution', () {
      testWidgets('places all persons in the top left quarter only', (
        tester,
      ) async {
        await showSheet(tester, [(ordinal: 1, puzzle: man)]);

        final gridView = tester.widget<PuzzleGridView>(
          find.byType(PuzzleGridView),
        );
        expect(gridView.placements.values.map((it) => it.name), [
          'Anna',
          'Cora',
        ]);
        expect(
          tester.getRect(find.byType(PuzzleGridView)).bottom,
          lessThanOrEqualTo(PuzzleSheet.heightPoints / 2),
        );
        expect(
          tester.getRect(find.byType(PuzzleGridView)).right,
          lessThanOrEqualTo(PuzzleSheet.widthPoints / 2),
        );
        expect(tester.takeException(), isNull);
      });
    });

    group('given four solutions', () {
      testWidgets('arranges them in a 2x2 grid', (tester) async {
        await showSheet(tester, [
          (ordinal: 1, puzzle: man),
          (ordinal: 2, puzzle: woman),
          (ordinal: 3, puzzle: man),
          (ordinal: 4, puzzle: woman),
        ]);

        final gridViews = find.byType(PuzzleGridView);
        expect(gridViews, findsNWidgets(4));
        final first = tester.getRect(gridViews.at(0));
        final second = tester.getRect(gridViews.at(1));
        final third = tester.getRect(gridViews.at(2));
        expect(second.top, first.top);
        expect(second.left, greaterThanOrEqualTo(first.right));
        expect(third.left, first.left);
        expect(third.top, greaterThanOrEqualTo(first.bottom));
        expect(tester.takeException(), isNull);
      });
    });
  });
}
