import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/internal/character_grid.dart';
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
          theme: buildTheme(AppColorScheme.terracottaSand),
          home: Scaffold(body: PuzzleSheet(puzzle: shown, ordinal: 1)),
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
      testWidgets('shows directly below the title', (tester) async {
        await showSheet(tester, shown: puzzle.copyWith(description: 'Story'));

        expect(
          tester.getTopLeft(find.text('Story')).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(find.text('1. Villa')).dy),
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
            roomDefinitionId: 0,
            roomId: 0,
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

      testWidgets('given no objects, centers the grid across the width', (
        tester,
      ) async {
        await showSheet(tester);

        expect(
          tester.getCenter(find.byType(PuzzleGridView)).dx,
          closeTo(PuzzleSheet.widthPoints / 2, 0.5),
        );
      });

      testWidgets('given objects, puts the grid left of the legend', (
        tester,
      ) async {
        await showSheet(tester, shown: withCells({0: cell(ObjectType.flower)}));

        expect(
          tester.getTopRight(find.byType(PuzzleGridView)).dx,
          lessThanOrEqualTo(tester.getTopLeft(find.text('Besetzbar')).dx),
        );
      });

      testWidgets(
        'aligns object names left and variant textures right, vertically centered',
        (tester) async {
          await showSheet(
            tester,
            shown: withCells({
              0: cell(ObjectType.flower),
              1: cell(ObjectType.cobweb),
            }),
          );

          final card = cardFor('Besetzbar');
          Finder legendPicture(ObjectType type) => find.descendant(
            of: card,
            matching: find.byWidgetPredicate(
              (widget) => widget is ObjectPicture && widget.objectType == type,
            ),
          );

          final flowerName = tester.getRect(find.text('Blume'));
          final cobwebName = tester.getRect(find.text('Spinnennetz'));
          final flowerIcon = tester.getRect(legendPicture(ObjectType.flower));
          final cobwebIcon = tester.getRect(legendPicture(ObjectType.cobweb));

          expect(flowerName.left, closeTo(cobwebName.left, 0.5));
          expect(flowerName.right, lessThan(flowerIcon.left));
          expect(cobwebName.right, lessThan(cobwebIcon.left));
          expect(flowerIcon.right, closeTo(cobwebIcon.right, 0.5));
          expect(flowerName.center.dy, closeTo(flowerIcon.center.dy, 0.5));
          expect(cobwebName.center.dy, closeTo(cobwebIcon.center.dy, 0.5));
        },
      );

      testWidgets(
        'given five variants of an object, arranges them in a flush 3-column '
        'grid with a right-aligned last row',
        (tester) async {
          final variants = ObjectType.flower.variants.take(5).toList();
          await showSheet(
            tester,
            shown: withCellList([
              for (final variant in variants)
                cell(ObjectType.flower, variant: variant),
            ]),
          );

          final card = cardFor('Besetzbar');
          final pictures = find.descendant(
            of: card,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is ObjectPicture &&
                  widget.objectType == ObjectType.flower,
            ),
          );
          final rects = [
            for (var index = 0; index < 5; index++)
              tester.getRect(pictures.at(index)),
          ];

          for (final rect in rects) {
            expect(rect.width, closeTo(28.0, 0.1));
            expect(rect.height, closeTo(28.0, 0.1));
          }
          expect(rects[1].top, closeTo(rects[0].top, 0.1));
          expect(rects[2].top, closeTo(rects[0].top, 0.1));
          expect(rects[1].left, closeTo(rects[0].right, 0.1));
          expect(rects[2].left, closeTo(rects[1].right, 0.1));
          expect(rects[3].top, closeTo(rects[0].bottom, 0.1));
          expect(rects[4].top, closeTo(rects[0].bottom, 0.1));
          expect(rects[3].left, closeTo(rects[1].left, 0.1));
          expect(rects[4].left, closeTo(rects[2].left, 0.1));
          expect(
            tester.getCenter(find.text('Blume')).dy,
            closeTo((rects[0].top + rects[4].bottom) / 2, 0.5),
          );
        },
      );

      testWidgets(
        'shrinks the legend to its natural width so fewer variant columns '
        'give the grid more width',
        (tester) async {
          final widths = <({double card, double grid})>[];
          for (final count in [1, 2, 3]) {
            await showSheet(
              tester,
              shown: withCellList([
                for (final variant in ObjectType.rail.variants.take(count))
                  cell(ObjectType.rail, variant: variant),
              ]),
            );
            widths.add((
              card: tester.getRect(cardFor('Besetzbar')).width,
              grid: tester.getRect(find.byType(PuzzleGridView)).width,
            ));
          }

          expect(widths[1].card - widths[0].card, closeTo(28.0, 0.5));
          expect(widths[2].card - widths[1].card, closeTo(28.0, 0.5));
          expect(widths[0].grid - widths[1].grid, closeTo(28.0, 0.5));
          expect(widths[1].grid - widths[2].grid, closeTo(28.0, 0.5));
        },
      );

      testWidgets(
        'does not cap legend width when an entry is naturally wider',
        (tester) async {
          await showSheet(
            tester,
            shown: withCellList([
              for (final variant in ObjectType.endPortalFrame.variants)
                cell(ObjectType.endPortalFrame, variant: variant),
            ]),
          );

          final card = tester.getRect(cardFor('Nicht besetzbar'));
          final label = tester.getRect(find.text('Endportalrahmen'));
          final pictures = find.descendant(
            of: cardFor('Nicht besetzbar'),
            matching: find.byType(ObjectPicture),
          );
          final firstIcon = tester.getRect(pictures.first);

          expect(tester.takeException(), isNull);
          expect(card.width, greaterThan(170.0));
          expect(label.right, lessThan(firstIcon.left));
        },
      );

      for (final scenario in [
        (
          name: 'wider non-occupiable card',
          cells: [
            cell(ObjectType.flower),
            for (final variant in ObjectType.endPortalFrame.variants)
              cell(ObjectType.endPortalFrame, variant: variant),
          ],
        ),
        (
          name: 'wider occupiable card',
          cells: [
            for (final variant in ObjectType.rail.variants.take(3))
              cell(ObjectType.rail, variant: variant),
            cell(ObjectType.cobweb),
            cell(ObjectType.barrel),
          ],
        ),
      ]) {
        testWidgets(
          'given a ${scenario.name}, stretches both cards to the same width',
          (tester) async {
            await showSheet(tester, shown: withCellList(scenario.cells));

            double rightmostIconRight(String heading) => tester
                .getRect(
                  find
                      .descendant(
                        of: cardFor(heading),
                        matching: find.byType(ObjectPicture),
                      )
                      .last,
                )
                .right;

            final occupiableCard = tester.getRect(cardFor('Besetzbar'));
            final nonOccupiableCard = tester.getRect(
              cardFor('Nicht besetzbar'),
            );

            expect(occupiableCard.width, closeTo(nonOccupiableCard.width, 0.5));
            expect(occupiableCard.left, closeTo(nonOccupiableCard.left, 0.5));
            expect(
              rightmostIconRight('Besetzbar'),
              closeTo(rightmostIconRight('Nicht besetzbar'), 0.5),
            );
          },
        );
      }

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
        expect(
          tester.getRect(cardFor('Nicht besetzbar')).bottom,
          lessThanOrEqualTo(PuzzleSheet.heightPoints),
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

    testWidgets('given extremely long names, then the characters leave at '
        'least half of the remaining space for the grid and stay centered', (
      tester,
    ) async {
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

      final personGrid = tester.getRect(find.byType(CharacterGrid));
      final gridView = tester.getRect(find.byType(PuzzleGridView));
      expect(tester.takeException(), isNull);
      expect(personGrid.height, lessThanOrEqualTo(gridView.height + 0.5));
      expect(personGrid.center.dx, closeTo(PuzzleSheet.widthPoints / 2, 0.5));
    });

    testWidgets('given many characters, then title and description keep the '
        'same size as with few characters and fewer characters give the grid '
        'more height', (tester) async {
      const description = 'Ein geheimnisvoller Fall in der Villa.';
      final base = puzzle.copyWith(description: description);

      await showCharacters(
        tester,
        base.copyWith(characters: createCharacters(2)),
      );
      final titleFew = tester.getRect(find.text('1. Villa'));
      final descriptionFew = tester.getRect(find.text(description));
      final mapFew = tester.getRect(find.byType(PuzzleGridView));

      await showCharacters(
        tester,
        base.copyWith(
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
      final titleMany = tester.getRect(find.text('1. Villa'));
      final descriptionMany = tester.getRect(find.text(description));
      final mapMany = tester.getRect(find.byType(PuzzleGridView));

      expect(titleMany.height, titleFew.height);
      expect(descriptionMany.height, descriptionFew.height);
      expect(mapFew.height, greaterThan(mapMany.height));
    });
  });
}
