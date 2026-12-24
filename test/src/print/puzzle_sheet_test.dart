import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/internal/person_grid.dart';
import 'package:murdoku_crafter/src/print/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import '../create_test_puzzle.dart';
import '../multi_cell_variant_of.dart';

void main() {
  group('PuzzleSheet', () {
    setUpAll(() async {
      final nunitoLoader = FontLoader('Nunito');
      for (final weight in ['Regular', 'Bold']) {
        nunitoLoader.addFont(
          rootBundle.load('assets/fonts/Nunito-$weight.ttf'),
        );
      }
      await nunitoLoader.load();
      final pixelFontLoader = FontLoader(pixelFontFamily);
      pixelFontLoader.addFont(
        rootBundle.load('assets/fonts/Jersey10-Regular.ttf'),
      );
      await pixelFontLoader.load();
    });

    final puzzle = createTestPuzzle(id: '1', name: 'Villa');

    final puzzleWithPersons = puzzle.copyWith(
      persons: [
        Person(
          id: 0,
          name: 'Anna',
          gender: Gender.woman,
          skin: Skin.defaultSkin,
          isVictim: false,
          clue: const Clue([InRowCondition(row: 1, isNegated: false)]),
        ),
        Person(
          id: 1,
          name: 'Bert',
          gender: Gender.man,
          skin: Skin.defaultSkin,
          isVictim: false,
        ),
        Person(
          id: 2,
          name: 'Cora',
          gender: Gender.woman,
          skin: Skin.defaultSkin,
          isVictim: true,
        ),
      ],
    );

    Future<void> showPersons(WidgetTester tester, Puzzle shown) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(
        PuzzleSheet.widthPoints,
        PuzzleSheet.heightPoints,
      );
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(AppColorScheme.terracottaSand),
          home: Scaffold(body: PuzzleSheet(puzzle: shown, ordinal: 1)),
        ),
      );
      await tester.pumpAndSettle();
    }

    List<Person> createPersons(int count, {Clue clue = Clue.none}) => [
      for (var id = 0; id < count; id++)
        Person(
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
      AppColorScheme? colorScheme,
      Puzzle? shown,
      int ordinal = 1,
    }) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(
        PuzzleSheet.widthPoints,
        PuzzleSheet.heightPoints,
      );
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(colorScheme ?? AppColorScheme.terracottaSand),
          home: Scaffold(
            body: PuzzleSheet(puzzle: shown ?? puzzle, ordinal: ordinal),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the numbered puzzle name and an empty grid', (
      tester,
    ) async {
      await showSheet(tester);

      final gridView = tester.widget<PuzzleGridView>(
        find.byType(PuzzleGridView),
      );
      expect(find.text('1. Villa'), findsOneWidget);
      expect(gridView.puzzle, puzzle);
      expect(gridView.placements, isEmpty);
      expect(gridView.candidateMarks, isEmpty);
      expect(gridView.exclusionMarks, isEmpty);
      expect(gridView.blockedCells, isEmpty);
    });

    testWidgets('given a blank description, then it is not shown', (
      tester,
    ) async {
      await showSheet(tester, shown: puzzle.copyWith(description: '   '));

      expect(find.text('   '), findsNothing);
    });

    testWidgets('given two color schemes, then the title follows the text '
        'color', (tester) async {
      for (final colorScheme in [
        AppColorScheme.terracottaSand,
        AppColorScheme.sageOat,
      ]) {
        await showSheet(tester, colorScheme: colorScheme);

        final title = tester.widget<Text>(find.text('1. Villa'));
        expect(title.style?.color, colorScheme.text);
      }
    });

    testWidgets('given an ordinal, prefixes the title with it', (tester) async {
      await showSheet(tester, ordinal: 3);

      expect(find.text('3. Villa'), findsOneWidget);
    });

    group('description', () {
      testWidgets('given one, then it is shown', (tester) async {
        await showSheet(tester, shown: puzzle.copyWith(description: 'Story'));

        expect(find.text('Story'), findsOneWidget);
      });

      testWidgets('given a very long one, nothing overflows', (tester) async {
        await showSheet(
          tester,
          shown: puzzle.copyWith(description: 'Story ' * 300),
        );

        expect(tester.takeException(), isNull);
      });
    });

    group('given any color scheme', () {
      for (final colorScheme in [
        AppColorScheme.terracottaSand,
        AppColorScheme.sageOat,
      ]) {
        testWidgets('paints the page in ${colorScheme.name} background', (
          tester,
        ) async {
          await showSheet(tester, colorScheme: colorScheme);

          final page = tester.widget<ColoredBox>(
            find
                .descendant(
                  of: find.byType(PuzzleSheet),
                  matching: find.byType(ColoredBox),
                )
                .first,
          );
          expect(page.color, colorScheme.background);
        });

        testWidgets('paints person cards in ${colorScheme.name} secondary', (
          tester,
        ) async {
          await showSheet(
            tester,
            colorScheme: colorScheme,
            shown: puzzleWithPersons,
          );

          final cardColors = tester
              .widgetList<DecoratedBox>(
                find.descendant(
                  of: find.byType(PersonGrid),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .map((box) => (box.decoration as BoxDecoration).color)
              .toList();
          expect(cardColors, [
            colorScheme.secondary,
            colorScheme.secondary,
            colorScheme.secondary,
          ]);
        });
      }
    });

    group('legend', () {
      Cell cell(ObjectType type, {ObjectVariant? variant, int? partIndex}) =>
          Cell(
            areaDefinitionId: 0,
            areaId: 0,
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

      Puzzle withCellList(List<Cell> cells) => cells.indexed.fold(
        puzzle,
        (result, entry) => result.withCellAt(
          CellPosition(
            column: entry.$1 % puzzle.columnCount,
            row: entry.$1 ~/ puzzle.columnCount,
          ),
          entry.$2,
        ),
      );

      Finder cardFor(String title) => find.ancestor(
        of: find.text(title),
        matching: find.byType(DecoratedBox),
      );

      List<ObjectVariant?> legendVariants(
        WidgetTester tester,
        ObjectType type,
      ) {
        final card = cardFor(
          type.isOccupiable ? 'Besetzbar' : 'Nicht besetzbar',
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

      testWidgets('given only non-occupiable objects, shows one card', (
        tester,
      ) async {
        await showSheet(tester, shown: withCells({0: cell(ObjectType.barrel)}));

        expect(find.text('Besetzbar'), findsNothing);
        expect(find.text('Nicht besetzbar'), findsOneWidget);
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
            edgeObjects: {
              const CellEdge.horizontal(columnIndex: 0, nextRowIndex: 1):
                  ObjectType.window,
            },
          ),
        );

        expect(find.text('Besetzbar'), findsNothing);
        expect(find.text('Nicht besetzbar'), findsNothing);
      });

      testWidgets('given no objects, shows no cards', (tester) async {
        await showSheet(tester);

        expect(find.text('Besetzbar'), findsNothing);
        expect(find.text('Nicht besetzbar'), findsNothing);
      });

      testWidgets('names each object', (tester) async {
        await showSheet(
          tester,
          shown: withCells({
            0: cell(ObjectType.flower),
            1: cell(ObjectType.cobweb),
          }),
        );

        expect(find.text('Blume'), findsOneWidget);
        expect(find.text('Spinnennetz'), findsOneWidget);
      });

      testWidgets('given five variants of an object, shows all of them', (
        tester,
      ) async {
        final variants = ObjectType.flower.variants.take(5).toList();
        await showSheet(
          tester,
          shown: withCellList([
            for (final variant in variants)
              cell(ObjectType.flower, variant: variant),
          ]),
        );

        expect(
          legendVariants(tester, ObjectType.flower),
          unorderedEquals(variants),
        );
      });

      testWidgets('given many objects, scales down without overflowing', (
        tester,
      ) async {
        await showSheet(
          tester,
          shown: withCellList([
            cell(ObjectType.cobweb),
            cell(ObjectType.flower),
            cell(ObjectType.mushroom),
            cell(ObjectType.torch),
            cell(ObjectType.minecart),
            cell(ObjectType.boat),
            cell(ObjectType.barrel),
            cell(ObjectType.melon),
            cell(ObjectType.pumpkin),
            cell(ObjectType.cactus),
            cell(ObjectType.cake),
            cell(ObjectType.bookshelf),
          ]),
        );

        expect(tester.takeException(), isNull);
      });
    });

    testWidgets('shows every person with name and clue', (tester) async {
      await showPersons(tester, puzzleWithPersons);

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

    testWidgets('given 12 persons with long clues, then nothing overflows', (
      tester,
    ) async {
      await showPersons(
        tester,
        puzzle.copyWith(
          persons: createPersons(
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
  });
}
