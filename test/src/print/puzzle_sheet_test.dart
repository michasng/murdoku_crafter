import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/character_grid.dart';
import 'package:murdoku_crafter/src/map/index.dart';
import 'package:murdoku_crafter/src/print/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import '../create_test_puzzle.dart';
import '../multi_cell_variant_of.dart';

void main() {
  group('PuzzleSheet', () {
    setUpAll(() async {
      final fontLoader = FontLoader('Nunito');
      for (final weight in ['Regular', 'Bold']) {
        fontLoader.addFont(rootBundle.load('assets/fonts/Nunito-$weight.ttf'));
      }
      await fontLoader.load();
    });

    final puzzle = createTestPuzzle(id: '1', name: 'Villa');

    final puzzleWithCharacters = puzzle.copyWith(
      characters: [
        Character(
          id: 0,
          name: 'Anna',
          gender: Gender.woman,
          skin: Skin.defaultSkin,
          isVictim: false,
          clue: const Clue([InRowCondition(row: 1, isNegated: false)]),
        ),
        Character(
          id: 1,
          name: 'Bert',
          gender: Gender.man,
          skin: Skin.defaultSkin,
          isVictim: false,
        ),
        Character(
          id: 2,
          name: 'Cora',
          gender: Gender.woman,
          skin: Skin.defaultSkin,
          isVictim: true,
        ),
      ],
    );

    Future<void> showCharacters(WidgetTester tester, Puzzle shown) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(
        PuzzleSheet.widthPoints,
        PuzzleSheet.heightPoints,
      );
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(AppPalette.terracottaSand),
          home: Scaffold(body: PuzzleSheet(puzzle: shown)),
        ),
      );
      await tester.pumpAndSettle();
    }

    List<Character> createCharacters(int count, {Clue clue = Clue.none}) => [
      for (var id = 0; id < count; id++)
        Character(
          id: id,
          name: 'Name$id',
          gender: Gender.man,
          skin: Skin.defaultSkin,
          isVictim: false,
          clue: clue,
        ),
    ];

    Future<void> showSheet(
      WidgetTester tester, {
      AppPalette? palette,
      Puzzle? shown,
      int? ordinal,
    }) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(
        PuzzleSheet.widthPoints,
        PuzzleSheet.heightPoints,
      );
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(palette ?? AppPalette.terracottaSand),
          home: Scaffold(
            body: PuzzleSheet(puzzle: shown ?? puzzle, ordinal: ordinal),
          ),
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

    testWidgets('given a blank description, then it is not shown', (
      tester,
    ) async {
      await showSheet(tester, shown: puzzle.copyWith(description: '   '));

      expect(find.text('   '), findsNothing);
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

    testWidgets('given an ordinal, prefixes the title with it', (tester) async {
      await showSheet(tester, ordinal: 3);

      expect(find.text('3. Villa'), findsOneWidget);
    });

    group('description', () {
      testWidgets('shows directly below the title', (tester) async {
        await showSheet(tester, shown: puzzle.copyWith(description: 'Story'));

        expect(
          tester.getTopLeft(find.text('Story')).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(find.text('Villa')).dy),
        );
      });

      testWidgets('given a very long one, nothing overflows', (tester) async {
        await showSheet(
          tester,
          shown: puzzle.copyWith(description: 'Story ' * 300),
        );

        expect(tester.takeException(), isNull);
      });
    });

    group('given any palette', () {
      for (final palette in [AppPalette.terracottaSand, AppPalette.sageOat]) {
        testWidgets('paints the page in ${palette.name} background', (
          tester,
        ) async {
          await showSheet(tester, palette: palette);

          final page = tester.widget<ColoredBox>(
            find
                .descendant(
                  of: find.byType(PuzzleSheet),
                  matching: find.byType(ColoredBox),
                )
                .first,
          );
          expect(page.color, palette.background);
        });

        testWidgets('paints person cards in ${palette.name} secondary', (
          tester,
        ) async {
          await showSheet(
            tester,
            palette: palette,
            shown: puzzleWithCharacters,
          );

          final cardColors = tester
              .widgetList<DecoratedBox>(
                find.descendant(
                  of: find.byType(CharacterGrid),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .map((box) => (box.decoration as BoxDecoration).color)
              .toList();
          expect(cardColors, [
            palette.secondary,
            palette.secondary,
            palette.secondary,
          ]);
        });
      }
    });

    group('legend', () {
      Cell cell(ObjectType type, {ObjectVariant? variant, int? partIndex}) =>
          Cell(
            roomDefinitionId: 0,
            objectType: type,
            objectVariant: variant,
            objectOrientation: partIndex == null
                ? null
                : ObjectType.defaultOrientation,
            objectPartIndex: partIndex,
          );

      Puzzle withCells(Map<int, Cell> cellsByColumn) =>
          cellsByColumn.entries.fold(
            puzzle,
            (result, entry) => result.withCellAt(
              CellPosition(column: entry.key, row: 0),
              entry.value,
            ),
          );

      List<ObjectVariant?> legendVariants(
        WidgetTester tester,
        ObjectType type,
      ) {
        final card = find.ancestor(
          of: find.text(type.isOccupiable ? 'Besetzbar' : 'Nicht besetzbar'),
          matching: find.byType(DecoratedBox),
        );
        return tester
            .widgetList<ObjectPicture>(
              find.descendant(of: card, matching: find.byType(ObjectPicture)),
            )
            .where((picture) => picture.objectType == type)
            .map((picture) => picture.variant)
            .toList();
      }

      testWidgets('lists occupiable and non-occupiable cards', (tester) async {
        await showSheet(
          tester,
          shown: withCells({
            0: cell(ObjectType.flower),
            1: cell(ObjectType.barrel),
          }),
        );

        expect(find.text('Besetzbar'), findsOneWidget);
        expect(find.text('Nicht besetzbar'), findsOneWidget);
      });

      testWidgets('given only occupiable objects, shows one card', (
        tester,
      ) async {
        await showSheet(tester, shown: withCells({0: cell(ObjectType.flower)}));

        expect(find.text('Besetzbar'), findsOneWidget);
        expect(find.text('Nicht besetzbar'), findsNothing);
      });

      testWidgets('shows only placed variants, once each', (tester) async {
        final poppy = ObjectType.flower.variantWithId('poppy');
        await showSheet(
          tester,
          shown: withCells({
            0: cell(ObjectType.flower, variant: poppy),
            1: cell(ObjectType.flower, variant: poppy),
          }),
        );

        expect(legendVariants(tester, ObjectType.flower), [poppy]);
      });

      testWidgets('shows multi-cell objects as one combined picture', (
        tester,
      ) async {
        final largeChest = multiCellVariantOf(ObjectType.chest);
        await showSheet(
          tester,
          shown: withCells({
            0: cell(ObjectType.chest, variant: largeChest, partIndex: 0),
            1: cell(ObjectType.chest, variant: largeChest, partIndex: 1),
          }),
        );

        expect(legendVariants(tester, ObjectType.chest), [largeChest]);
      });

      testWidgets('omits windows', (tester) async {
        await showSheet(
          tester,
          shown: puzzle.copyWith(
            borderObjects: {
              const BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 1):
                  ObjectType.window,
            },
          ),
        );

        expect(find.text('Besetzbar'), findsNothing);
        expect(find.text('Nicht besetzbar'), findsNothing);
      });

      testWidgets('given no objects, centers the map across the width', (
        tester,
      ) async {
        await showSheet(tester);

        expect(
          tester.getCenter(find.byType(MapView)).dx,
          closeTo(PuzzleSheet.widthPoints / 2, 0.5),
        );
      });

      testWidgets('given objects, puts the map left of the legend', (
        tester,
      ) async {
        await showSheet(tester, shown: withCells({0: cell(ObjectType.flower)}));

        expect(
          tester.getTopRight(find.byType(MapView)).dx,
          lessThanOrEqualTo(tester.getTopLeft(find.text('Besetzbar')).dx),
        );
      });
    });

    testWidgets('shows every character with name and clue', (tester) async {
      await showCharacters(tester, puzzleWithCharacters);

      expect(find.text('Anna'), findsOneWidget);
      expect(find.text('Bert (Er)'), findsOneWidget);
      expect(find.text('Cora'), findsOneWidget);
      expect(
        find.text('Sie war in Zeile 2.', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Kein Hinweis'), findsOneWidget);
      expect(
        find.text(
          'Sie war allein mit der Person, die den Mord begangen hat.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.byType(SkinPicture), findsNWidgets(3));
    });

    testWidgets('given five characters, then four share the first row', (
      tester,
    ) async {
      await showCharacters(
        tester,
        puzzle.copyWith(characters: createCharacters(5)),
      );

      double top(int id) => tester.getTopLeft(find.text('Name$id (Er)')).dy;
      expect(top(1), top(0));
      expect(top(3), top(0));
      expect(top(4), greaterThan(top(0)));
    });

    testWidgets('shows no solution', (tester) async {
      await showCharacters(tester, puzzleWithCharacters);

      expect(find.textContaining('Lösung'), findsNothing);
      expect(find.textContaining('Täter'), findsNothing);
    });

    testWidgets('given 12 characters with long clues, then nothing overflows', (
      tester,
    ) async {
      await showCharacters(
        tester,
        puzzle.copyWith(
          characters: createCharacters(
            12,
            clue: const Clue([
              DirectionCondition(
                directions: {CardinalDirection.south},
                person: NamedPerson(0),
                isUnique: true,
              ),
            ]),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('given extremely long names, then the characters stay in the '
        'top half and centered', (tester) async {
      await showCharacters(
        tester,
        puzzle.copyWith(
          characters: [
            for (var id = 0; id < 12; id++)
              Character(
                id: id,
                name: 'VeryLongName' * 12,
                gender: Gender.man,
                skin: Skin.defaultSkin,
                isVictim: false,
              ),
          ],
        ),
      );

      final grid = tester.getRect(find.byType(CharacterGrid));
      expect(tester.takeException(), isNull);
      expect(grid.bottom, lessThanOrEqualTo(PuzzleSheet.heightPoints / 2));
      expect(grid.center.dx, closeTo(PuzzleSheet.widthPoints / 2, 0.5));
    });
  });
}
