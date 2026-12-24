import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/internal/object_asset_path.dart';
import 'package:murdoku_crafter/src/internal/object_part_asset_path.dart';
import 'package:murdoku_crafter/src/internal/window_asset_path.dart';
import 'package:murdoku_crafter/src/view/index.dart';

import '../grid_paint_order_of.dart';

const _bedroom = AreaDefinition(
  id: 1,
  name: 'Schlafzimmer',
  texture: AreaTexture('bretter_eiche'),
);

final _horizontalWindowFinder = find.image(
  AssetImage(windowAssetPath(CellEdgeOrientation.horizontal)),
);
final _verticalWindowFinder = find.image(
  AssetImage(windowAssetPath(CellEdgeOrientation.vertical)),
);

final _poppyVariant = ObjectType.flower.otherVariants.first;
final _cactusAsset = objectAssetPath(ObjectType.cactus.defaultVariant);
final _flowerAsset = objectAssetPath(ObjectType.flower.defaultVariant);

String _bedPartAsset(CardinalDirection orientation, int partIndex) =>
    objectPartAssetPath(
      ObjectType.bed,
      ObjectType.bed.defaultVariant,
      orientation,
      partIndex,
    );

String _assetNameOf(Image picture) => switch (picture.image) {
  AssetImage(:final assetName) => assetName,
  _ => throw StateError('Not an asset image.'),
};

final _puzzle = Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: 4,
  rowCount: 2,
  cells: [
    Cell(areaDefinitionId: 1, areaId: 1),
    Cell(areaDefinitionId: 2, areaId: 2),
    Cell(areaDefinitionId: 1, areaId: 1),
    Cell(areaDefinitionId: 1, areaId: 1),
    Cell(areaDefinitionId: 1, areaId: 1),
    Cell(areaDefinitionId: 2, areaId: 2),
    Cell(areaDefinitionId: 1, areaId: 1),
    Cell.empty,
  ],
  areaDefinitions: const [
    _bedroom,
    AreaDefinition(id: 2, name: 'Flur', texture: AreaTexture('sand')),
  ],
  persons: [],
  status: PuzzleStatus.unchecked,
);

Future<ui.Image> _createImage(int width, int height) {
  final completer = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    Uint8List(width * height * 4),
    width,
    height,
    ui.PixelFormat.rgba8888,
    completer.complete,
  );
  return completer.future;
}

void main() {
  group('PuzzleGridView', () {
    const firstCell = CellPosition(column: 0, row: 0);
    const secondRowThirdColumn = CellPosition(column: 2, row: 1);

    Future<void> showGrid(WidgetTester tester, {required Size size}) =>
        tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: SizedBox.fromSize(
                size: size,
                child: PuzzleGridView(puzzle: _puzzle),
              ),
            ),
          ),
        );

    testWidgets('then rows and columns are numbered from 1', (tester) async {
      await showGrid(tester, size: const Size(500, 300));

      expect(find.text('1'), findsNWidgets(2));
      expect(find.text('2'), findsNWidgets(2));
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('then every area is labelled', (tester) async {
      await showGrid(tester, size: const Size(500, 300));

      expect(find.text('Schlafzimmer 1'), findsOneWidget);
      expect(find.text('Flur'), findsOneWidget);
      expect(find.text('Schlafzimmer 2'), findsOneWidget);
    });

    testWidgets('given a wide space, then cells stay square', (tester) async {
      await showGrid(tester, size: const Size(500, 300));

      final gridSize = tester.getSize(
        find.descendant(
          of: find.byType(PuzzleGridView),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(gridSize, const Size(300, 150));
    });

    testWidgets('then the cells are centered in the view', (tester) async {
      await showGrid(tester, size: const Size(600, 400));

      final grid = tester.getRect(
        find.descendant(
          of: find.byType(PuzzleGridView),
          matching: find.byType(CustomPaint),
        ),
      );
      final view = tester.getRect(find.byType(PuzzleGridView));
      expect(grid.left - view.left, view.right - grid.right);
      expect(grid.top - view.top, view.bottom - grid.bottom);
    });

    group('given a tall space', () {
      Future<Rect> showTallGrid(
        WidgetTester tester, {
        required AlignmentGeometry alignment,
        bool symmetric = true,
      }) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 500,
                height: 500,
                child: PuzzleGridView(
                  puzzle: _puzzle,
                  alignment: alignment,
                  symmetric: symmetric,
                ),
              ),
            ),
          ),
        );
        final gridFinder = find.descendant(
          of: find.byType(PuzzleGridView),
          matching: find.byType(CustomPaint),
        );
        return tester.getRect(gridFinder);
      }

      testWidgets('when aligned top-center, then the grid touches the top and '
          'is horizontally centered', (tester) async {
        final grid = await showTallGrid(tester, alignment: Alignment.topCenter);
        final space = tester.getRect(find.byType(PuzzleGridView));

        expect(grid.top - space.top, closeTo(500 / 6, 0.001));
        expect(
          grid.left - space.left,
          closeTo(space.right - grid.right, 0.001),
        );
      });

      testWidgets('when asymmetric and aligned bottom-right, then the grid '
          'touches the bottom and right', (tester) async {
        final grid = await showTallGrid(
          tester,
          alignment: Alignment.bottomRight,
          symmetric: false,
        );
        final space = tester.getRect(find.byType(PuzzleGridView));

        expect(grid.bottomRight, space.bottomRight);
      });
    });

    group('given objects, placements and exclusion marks', () {
      const anton = Person(
        id: 0,
        name: 'Anton',
        gender: Gender.man,
        skin: Skin.defaultSkin,
        isVictim: false,
      );

      Future<void> showFurnishedGrid(WidgetTester tester) {
        final cells = [..._puzzle.cells];
        cells[0] = const Cell(
          areaDefinitionId: 1,
          areaId: 1,
          objectType: ObjectType.flower,
        );
        cells[1] = const Cell(
          areaDefinitionId: 2,
          areaId: 2,
          objectType: ObjectType.craftingTable,
        );
        return tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: PuzzleGridView(
                puzzle: _puzzle.copyWith(cells: cells),
                placements: {firstCell: anton},
                exclusionMarks: {
                  CellPosition(column: 2, row: 0),
                  CellPosition(column: 0, row: 1),
                },
              ),
            ),
          ),
        );
      }

      testWidgets('given a cell with an object variant, then its own picture '
          'is drawn', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: PuzzleGridView(
                puzzle: _puzzle.copyWith(
                  cells: [
                    Cell(
                      areaDefinitionId: 1,
                      areaId: 1,
                      objectType: ObjectType.flower,
                      objectVariant: _poppyVariant,
                    ),
                    ..._puzzle.cells.skip(1),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(
          find.image(AssetImage(objectAssetPath(_poppyVariant))),
          findsOneWidget,
        );
        expect(find.image(AssetImage(_flowerAsset)), findsNothing);
      });

      testWidgets('then each object is drawn', (tester) async {
        await showFurnishedGrid(tester);

        final objectTypes = tester
            .widgetList<ObjectPicture>(find.byType(ObjectPicture))
            .map((picture) => picture.objectType);
        expect(
          objectTypes,
          unorderedEquals([ObjectType.flower, ObjectType.craftingTable]),
        );
      });

      testWidgets('then each placed person shows its initial', (tester) async {
        await showFurnishedGrid(tester);

        expect(find.text('A'), findsOneWidget);
      });

      testWidgets('then each exclusion mark is shown', (tester) async {
        await showFurnishedGrid(tester);

        expect(find.byType(ExclusionMark), findsNWidgets(2));
      });
    });

    group('given placed persons standing on the grid', () {
      const anton = Person(
        id: 0,
        name: 'Anton',
        gender: Gender.man,
        skin: Skin.defaultSkin,
        isVictim: false,
      );
      const berta = Person(
        id: 1,
        name: 'Berta',
        gender: Gender.woman,
        skin: Skin.defaultSkin,
        isVictim: false,
      );

      Future<void> showStandingPersons(
        WidgetTester tester,
        Map<CellPosition, Person> placements,
      ) async {
        final image = (await tester.runAsync(() => _createImage(16, 32)))!;
        await tester.pumpWidget(
          MaterialApp(
            home: SkinScope(
              images: {Skin.defaultSkin: image},
              child: Center(
                child: SizedBox(
                  width: 500,
                  height: 300,
                  child: PuzzleGridView(
                    puzzle: _puzzle,
                    placements: placements,
                  ),
                ),
              ),
            ),
          ),
        );
      }

      testWidgets('then a person is 1.8 cells tall, centered, with the feet '
          '0.25 cell above the cell bottom', (tester) async {
        await showStandingPersons(tester, {firstCell: anton});

        // The cell size is 75: 300 pixels over rows and number bands.
        final firstColumnNumber = tester.getRect(find.text('1').first);
        final person = tester.getRect(find.byType(StandingSkinPicture));
        expect(person.height, closeTo(135, 0.01));
        expect(person.width, closeTo(67.5, 0.01));
        expect(person.center.dx, closeTo(firstColumnNumber.center.dx, 0.01));
        expect(
          person.bottom,
          closeTo(firstColumnNumber.center.dy + 93.75, 0.01),
        );
      });

      testWidgets('then a person of a front row is drawn over a person of a '
          'back row', (tester) async {
        await showStandingPersons(tester, {
          secondRowThirdColumn: berta,
          firstCell: anton,
        });

        final tops = [
          for (final element in find.byType(StandingSkinPicture).evaluate())
            tester.getTopLeft(find.byWidget(element.widget)).dy,
        ];
        expect(tops, hasLength(2));
        expect(tops.first, lessThan(tops.last));
      });
    });

    testWidgets('given placed persons are decorated, then each is shown '
        'with its decoration', (tester) async {
      const anton = Person(
        id: 0,
        name: 'Anton',
        gender: Gender.man,
        skin: .defaultSkin,
        isVictim: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 500,
            height: 300,
            child: PuzzleGridView(
              puzzle: _puzzle,
              placements: {firstCell: anton},
              decoratePlacedPerson: (person, cellSizePixels, token) =>
                  KeyedSubtree(key: ValueKey(person.name), child: token),
            ),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('Anton')),
          matching: find.text('A'),
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'given marks, blocked cells, placed persons, area names and a cursor '
      'preview, then area names sit over placed persons, placed persons sit '
      'over marks and blocked cells, and cursor previews sit over area names',
      (tester) async {
        const anton = Person(
          id: 0,
          name: 'Anton',
          gender: Gender.man,
          skin: Skin.defaultSkin,
          isVictim: false,
        );
        const bianka = Person(
          id: 1,
          name: 'Bianka',
          gender: Gender.woman,
          skin: Skin.defaultSkin,
          isVictim: false,
        );
        const blockedCell = CellPosition(column: 1, row: 0);
        const candidateCell = CellPosition(column: 2, row: 0);
        const exclusionCell = CellPosition(column: 0, row: 1);
        const previewCell = CellPosition(column: 2, row: 1);

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: PuzzleGridView(
                puzzle: _puzzle.copyWith(persons: [anton, bianka]),
                blockedCells: {blockedCell},
                candidateMarks: {
                  candidateCell: [bianka],
                },
                exclusionMarks: {exclusionCell},
                placements: {firstCell: anton},
                cursorPreview: CursorPreview({
                  previewCell: CellCursorPreview(
                    placed: {const ExclusionIconVisual()},
                  ),
                }),
              ),
            ),
          ),
        );

        final blockedOrder = gridPaintOrderOf(
          tester,
          find
              .descendant(
                of: find.byType(PuzzleGridView),
                matching: find.byType(ColoredBox),
              )
              .first,
        );
        final candidateOrder = gridPaintOrderOf(tester, find.text('B'));
        final exclusionOrder = gridPaintOrderOf(
          tester,
          find.byType(ExclusionMark).first,
        );
        final personOrder = gridPaintOrderOf(
          tester,
          find.byType(StandingSkinPicture),
        );
        final areaNameOrder = gridPaintOrderOf(
          tester,
          find.text('Schlafzimmer 1'),
        );
        final cursorPreviewOrder = gridPaintOrderOf(
          tester,
          find.descendant(
            of: find.byType(Opacity),
            matching: find.byType(ExclusionMark),
          ),
        );

        expect(blockedOrder, lessThan(personOrder));
        expect(candidateOrder, lessThan(personOrder));
        expect(exclusionOrder, lessThan(personOrder));
        expect(personOrder, lessThan(areaNameOrder));
        expect(areaNameOrder, lessThan(cursorPreviewOrder));
      },
    );

    testWidgets(
      'given placed person underlays and overlays, then underlays sit over '
      'marks and behind placed persons, and overlays sit over area names and '
      'behind cursor previews',
      (tester) async {
        const anton = Person(
          id: 0,
          name: 'Anton',
          gender: Gender.man,
          skin: Skin.defaultSkin,
          isVictim: false,
        );
        const exclusionCell = CellPosition(column: 0, row: 1);
        const previewCell = CellPosition(column: 2, row: 1);

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: PuzzleGridView(
                puzzle: _puzzle.copyWith(persons: [anton]),
                exclusionMarks: {exclusionCell},
                placements: {firstCell: anton},
                cursorPreview: CursorPreview({
                  previewCell: CellCursorPreview(
                    placed: {const ExclusionIconVisual()},
                  ),
                }),
                buildPlacedPersonUnderlay: (person, cellSizePixels) =>
                    const Text('Underlay'),
                buildPlacedPersonOverlay: (person, cellSizePixels) =>
                    const Text('Overlay'),
              ),
            ),
          ),
        );

        final exclusionOrder = gridPaintOrderOf(
          tester,
          find.byType(ExclusionMark).first,
        );
        final underlayOrder = gridPaintOrderOf(tester, find.text('Underlay'));
        final personOrder = gridPaintOrderOf(
          tester,
          find.byType(StandingSkinPicture),
        );
        final areaNameOrder = gridPaintOrderOf(
          tester,
          find.text('Schlafzimmer 1'),
        );
        final overlayOrder = gridPaintOrderOf(tester, find.text('Overlay'));
        final cursorPreviewOrder = gridPaintOrderOf(
          tester,
          find.descendant(
            of: find.byType(Opacity),
            matching: find.byType(ExclusionMark),
          ),
        );

        expect(exclusionOrder, lessThan(underlayOrder));
        expect(underlayOrder, lessThan(personOrder));
        expect(personOrder, lessThan(areaNameOrder));
        expect(areaNameOrder, lessThan(overlayOrder));
        expect(overlayOrder, lessThan(cursorPreviewOrder));
      },
    );

    testWidgets('given candidate marks, then their initials are shown', (
      tester,
    ) async {
      const persons = [
        Person(
          id: 0,
          name: 'Anton',
          gender: Gender.man,
          skin: .defaultSkin,
          isVictim: false,
        ),
        Person(
          id: 1,
          name: 'Bianka',
          gender: Gender.woman,
          skin: .defaultSkin,
          isVictim: false,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 500,
            height: 300,
            child: PuzzleGridView(
              puzzle: _puzzle,
              candidateMarks: {firstCell: persons},
            ),
          ),
        ),
      );

      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.byType(SkinPicture), findsNothing);
    });

    group('given a candidate mark place preview', () {
      const anton = Person(
        id: 0,
        name: 'Anton',
        gender: Gender.man,
        skin: Skin.defaultSkin,
        isVictim: false,
      );
      const bianka = Person(
        id: 1,
        name: 'Bianka',
        gender: Gender.woman,
        skin: Skin.defaultSkin,
        isVictim: false,
      );
      final puzzle = _puzzle.copyWith(persons: [anton, bianka]);

      Future<void> showGrid(
        WidgetTester tester, {
        Map<CellPosition, List<Person>> candidateMarks = const {},
        CursorPreview cursorPreview = CursorPreview.none,
      }) => tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 500,
              height: 300,
              child: PuzzleGridView(
                puzzle: puzzle,
                candidateMarks: candidateMarks,
                cursorPreview: cursorPreview,
              ),
            ),
          ),
        ),
      );

      testWidgets('then the preview shows exactly where the note would land', (
        tester,
      ) async {
        await showGrid(
          tester,
          cursorPreview: CursorPreview({
            secondRowThirdColumn: CellCursorPreview(
              placed: {const CandidateInitialVisual(1)},
            ),
          }),
        );
        final previewTopLeft = tester.getTopLeft(find.text('B'));
        final previewSize = tester.getSize(find.text('B'));

        await showGrid(
          tester,
          candidateMarks: {
            secondRowThirdColumn: [bianka],
          },
        );

        expect(previewTopLeft, tester.getTopLeft(find.text('B')));
        expect(previewSize, tester.getSize(find.text('B')));
      });

      testWidgets('given other persons\' solid marks beneath, then the '
          'preview takes the next slot', (tester) async {
        await showGrid(
          tester,
          candidateMarks: {
            secondRowThirdColumn: [anton],
          },
          cursorPreview: CursorPreview({
            secondRowThirdColumn: CellCursorPreview(
              placed: {const CandidateInitialVisual(1)},
            ),
          }),
        );
        final previewTopLeft = tester.getTopLeft(find.text('B'));

        await showGrid(
          tester,
          candidateMarks: {
            secondRowThirdColumn: [anton, bianka],
          },
        );

        expect(previewTopLeft, tester.getTopLeft(find.text('B')));
      });
    });

    group('given a cursor preview on objects', () {
      Puzzle puzzleFromRows(List<String> rows) => Puzzle(
        id: 'id',
        name: 'Villa',
        columnCount: rows.first.length,
        rowCount: rows.length,
        cells: [
          for (final row in rows)
            for (final symbol in row.split(''))
              switch (symbol) {
                'T' => Cell(
                  areaDefinitionId: _bedroom.id,
                  areaId: _bedroom.id,
                  objectType: ObjectType.cactus,
                ),
                'S' => Cell(
                  areaDefinitionId: _bedroom.id,
                  areaId: _bedroom.id,
                  objectType: ObjectType.flower,
                ),
                _ => Cell(areaDefinitionId: _bedroom.id, areaId: _bedroom.id),
              },
        ],
        areaDefinitions: const [_bedroom],
        persons: const [],
        status: PuzzleStatus.unchecked,
      );

      Future<void> showGrid(
        WidgetTester tester, {
        required Puzzle puzzle,
        required CursorPreview cursorPreview,
      }) => tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 500,
              height: 300,
              child: PuzzleGridView(
                puzzle: puzzle,
                cursorPreview: cursorPreview,
              ),
            ),
          ),
        ),
      );

      Iterable<String> shownAssetNames(WidgetTester tester) =>
          tester.widgetList<Image>(find.byType(Image)).map(_assetNameOf);

      Iterable<String> previewAssetNames(WidgetTester tester) => tester
          .widgetList<Image>(
            find.descendant(
              of: find.byType(Opacity),
              matching: find.byType(Image),
            ),
          )
          .map(_assetNameOf);

      const hovered = CellPosition(column: 1, row: 1);
      const westOfHovered = CellPosition(column: 0, row: 1);

      testWidgets('given a cactus at the hovered cell, then the erase '
          'preview shows its picture', (tester) async {
        await showGrid(
          tester,
          puzzle: puzzleFromRows(['111', 'TT1', '111']),
          cursorPreview: CursorPreview({
            hovered: CellCursorPreview(
              erased: {const ObjectPictureVisual(ObjectType.cactus)},
            ),
          }),
        );

        expect(
          shownAssetNames(tester),
          unorderedEquals([_cactusAsset, _cactusAsset]),
        );
        expect(previewAssetNames(tester), unorderedEquals([_cactusAsset]));
      });

      testWidgets('given a place preview, then the preview shows the '
          'placed object\'s picture over the existing one', (tester) async {
        await showGrid(
          tester,
          puzzle: puzzleFromRows(['111', 'TS1', '111']),
          cursorPreview: CursorPreview({
            hovered: CellCursorPreview(
              placed: {const ObjectPictureVisual(ObjectType.cactus)},
            ),
          }),
        );

        expect(
          shownAssetNames(tester),
          unorderedEquals([_cactusAsset, _flowerAsset, _cactusAsset]),
        );
      });

      testWidgets('given a multi-cell place preview, then every previewed '
          'cell draws its placed visual at half opacity', (tester) async {
        await showGrid(
          tester,
          puzzle: puzzleFromRows(['111', '111', '111']),
          cursorPreview: CursorPreview({
            westOfHovered: CellCursorPreview(
              placed: {const ObjectPictureVisual(ObjectType.flower)},
            ),
            hovered: CellCursorPreview(
              placed: {const ObjectPictureVisual(ObjectType.craftingTable)},
            ),
          }),
        );

        final opacities = tester
            .widgetList<Opacity>(find.byType(Opacity))
            .map((opacity) => opacity.opacity);
        expect(opacities, [0.5, 0.5]);
        final gridRect = tester.getRect(
          find.descendant(
            of: find.byType(PuzzleGridView),
            matching: find.byType(CustomPaint),
          ),
        );
        Offset centerOf(CellPosition position) =>
            gridRect.topLeft +
            Offset(
              (position.column + 0.5) * gridRect.width / 3,
              (position.row + 0.5) * gridRect.height / 3,
            );
        String assetNameAt(CellPosition position) => _assetNameOf(
          tester
              .widgetList<Image>(find.byType(Image))
              .singleWhere(
                (picture) => tester
                    .getRect(find.byWidget(picture))
                    .contains(centerOf(position)),
              ),
        );
        expect(assetNameAt(westOfHovered), _flowerAsset);
        expect(
          assetNameAt(hovered),
          objectAssetPath(ObjectType.craftingTable.defaultVariant),
        );
      });

      testWidgets('given a multi-cell erase preview, then every erased cell '
          'suppresses its solid visual and draws it at half opacity', (
        tester,
      ) async {
        await showGrid(
          tester,
          puzzle: puzzleFromRows(['111', 'TT1', '11S']),
          cursorPreview: CursorPreview({
            westOfHovered: CellCursorPreview(
              erased: {const ObjectPictureVisual(ObjectType.cactus)},
            ),
            hovered: CellCursorPreview(
              erased: {const ObjectPictureVisual(ObjectType.cactus)},
            ),
          }),
        );

        expect(
          previewAssetNames(tester),
          unorderedEquals([_cactusAsset, _cactusAsset]),
        );
        expect(
          shownAssetNames(tester),
          unorderedEquals([_cactusAsset, _cactusAsset, _flowerAsset]),
        );
      });

      testWidgets('given a cell with both a place and an erase preview '
          'alongside another erased cell, then both erased solid visuals are '
          'suppressed and all preview visuals are drawn at half opacity', (
        tester,
      ) async {
        await showGrid(
          tester,
          puzzle: puzzleFromRows(['111', 'TT1', '111']),
          cursorPreview: CursorPreview({
            westOfHovered: CellCursorPreview(
              erased: {const ObjectPictureVisual(ObjectType.cactus)},
            ),
            hovered: CellCursorPreview(
              placed: {const ObjectPictureVisual(ObjectType.flower)},
              erased: {const ObjectPictureVisual(ObjectType.cactus)},
            ),
          }),
        );

        expect(
          previewAssetNames(tester),
          unorderedEquals([_cactusAsset, _cactusAsset, _flowerAsset]),
        );
        expect(shownAssetNames(tester), hasLength(3));
      });
    });

    group('given cells can be tapped and held', () {
      late List<CellPosition> tappedCells;
      late List<CellPosition> heldCells;

      setUp(() {
        tappedCells = [];
        heldCells = [];
      });

      Future<Offset> showTappableGrid(WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 500,
                height: 300,
                child: PuzzleGridView(
                  puzzle: _puzzle,
                  onCellTapped: tappedCells.add,
                  onCellHeld: heldCells.add,
                ),
              ),
            ),
          ),
        );
        return tester.getTopLeft(
              find.descendant(
                of: find.byType(PuzzleGridView),
                matching: find.byType(CustomPaint),
              ),
            ) +
            const Offset(187.5, 112.5);
      }

      testWidgets('when a cell is tapped, then it is reported as tapped', (
        tester,
      ) async {
        final center = await showTappableGrid(tester);

        await tester.tapAt(center);

        expect(tappedCells, [secondRowThirdColumn]);
        expect(heldCells, isEmpty);
      });

      testWidgets('when a cell is long pressed, then it is reported as held', (
        tester,
      ) async {
        final center = await showTappableGrid(tester);

        await tester.longPressAt(center);

        expect(heldCells, [secondRowThirdColumn]);
        expect(tappedCells, isEmpty);
      });

      testWidgets('when a cell is clicked secondarily, then it is not '
          'reported', (tester) async {
        final center = await showTappableGrid(tester);

        await tester.tapAt(center, buttons: kSecondaryButton);

        expect(tappedCells, isEmpty);
        expect(heldCells, isEmpty);
      });
    });

    group('given cells can be pointed at', () {
      late List<CellPosition> pointedCells;

      setUp(() => pointedCells = []);

      Future<void> showPointableGrid(WidgetTester tester) => tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 600,
              height: 400,
              child: PuzzleGridView(
                puzzle: _puzzle,
                onCellPointed: pointedCells.add,
              ),
            ),
          ),
        ),
      );

      Offset centerOf(WidgetTester tester, CellPosition position) {
        final gridTopLeft = tester.getTopLeft(
          find.descendant(
            of: find.byType(PuzzleGridView),
            matching: find.byType(CustomPaint),
          ),
        );
        const cellSizePixels = 100.0;
        return gridTopLeft +
            Offset(
              (position.column + 0.5) * cellSizePixels,
              (position.row + 0.5) * cellSizePixels,
            );
      }

      testWidgets('when a cell is tapped, then it is reported', (tester) async {
        await showPointableGrid(tester);

        await tester.tapAt(centerOf(tester, secondRowThirdColumn));

        expect(pointedCells, [secondRowThirdColumn]);
      });

      testWidgets('when a cell is tapped twice, then it is reported twice', (
        tester,
      ) async {
        await showPointableGrid(tester);

        await tester.tapAt(centerOf(tester, firstCell));
        await tester.tapAt(centerOf(tester, firstCell));

        expect(pointedCells, [firstCell, firstCell]);
      });

      for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
        testWidgets(
          'when dragged with $kind, then each cell is reported once',
          (tester) async {
            await showPointableGrid(tester);
            final gesture = await tester.startGesture(
              centerOf(tester, firstCell),
              kind: kind,
            );

            for (var step = 1; step <= 8; step++) {
              await gesture.moveBy(const Offset(25, 0));
            }
            await gesture.up();

            expect(pointedCells, [
              firstCell,
              const CellPosition(column: 1, row: 0),
              const CellPosition(column: 2, row: 0),
            ]);
          },
        );
      }

      testWidgets('when dragged fast, then the cells passed are reported', (
        tester,
      ) async {
        await showPointableGrid(tester);
        final gesture = await tester.startGesture(centerOf(tester, firstCell));

        await gesture.moveBy(const Offset(200, 0));
        await gesture.up();

        expect(pointedCells, [
          firstCell,
          const CellPosition(column: 1, row: 0),
          const CellPosition(column: 2, row: 0),
        ]);
      });

      testWidgets('when dragged outside the grid, then nothing is reported', (
        tester,
      ) async {
        await showPointableGrid(tester);
        final gesture = await tester.startGesture(centerOf(tester, firstCell));

        await gesture.moveBy(const Offset(0, -100));
        await gesture.up();

        expect(pointedCells, [firstCell]);
      });

      for (final (:buttons, :name) in [
        (buttons: kSecondaryButton, name: 'right'),
        (buttons: kMiddleMouseButton, name: 'middle'),
      ]) {
        testWidgets('when dragged with the $name mouse button, then nothing is '
            'reported', (tester) async {
          await showPointableGrid(tester);
          final gesture = await tester.startGesture(
            centerOf(tester, firstCell),
            kind: PointerDeviceKind.mouse,
            buttons: buttons,
          );

          for (var step = 1; step <= 8; step++) {
            await gesture.moveBy(const Offset(25, 0));
          }
          await gesture.up();

          expect(pointedCells, isEmpty);
        });
      }
    });

    group('given a hover preview over tappable cells', () {
      const anton = Person(
        id: 0,
        name: 'Anton',
        gender: Gender.man,
        skin: Skin.defaultSkin,
        isVictim: false,
      );
      final puzzle = _puzzle.copyWith(persons: [anton]);
      late List<CellPosition> tappedCells;
      late List<CellPosition> heldCells;

      setUp(() {
        tappedCells = [];
        heldCells = [];
      });

      Future<Offset> showHoverableGrid(WidgetTester tester) async {
        CellPosition? hoveredCell;
        await tester.pumpWidget(
          MaterialApp(
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 500,
                height: 300,
                child: TransformableView(
                  child: StatefulBuilder(
                    builder: (context, setState) => PuzzleGridView(
                      puzzle: puzzle,
                      cursorPreview: switch (hoveredCell) {
                        null => CursorPreview.none,
                        final cell => CursorPreview({
                          cell: CellCursorPreview(
                            placed: {CandidateInitialVisual(anton.id)},
                          ),
                        }),
                      },
                      onCellTapped: tappedCells.add,
                      onCellHeld: heldCells.add,
                      onHoveredCell: (cell) =>
                          setState(() => hoveredCell = cell),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        return tester.getTopLeft(
              find.descendant(
                of: find.byType(PuzzleGridView),
                matching: find.byType(CustomPaint),
              ),
            ) +
            const Offset(187.5, 112.5);
      }

      Future<TestGesture> hoverMouse(WidgetTester tester, Offset at) async {
        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await gesture.addPointer();
        addTearDown(gesture.removePointer);
        await gesture.moveTo(at);
        await tester.pump();
        return gesture;
      }

      testWidgets('when the mouse clicks the hovered cell, then the tap is '
          'reported', (tester) async {
        final center = await showHoverableGrid(tester);
        final mouse = await hoverMouse(tester, center);
        await mouse.moveTo(center - const Offset(75, 0));
        await tester.pump();
        await mouse.moveTo(center);
        await tester.pump();

        await mouse.down(center);
        await tester.pump();
        await mouse.up();
        await tester.pump();

        expect(tappedCells, [secondRowThirdColumn]);
      });

      testWidgets('when the mouse holds the hovered cell, then the hold is '
          'reported', (tester) async {
        final center = await showHoverableGrid(tester);
        final mouse = await hoverMouse(tester, center);
        await mouse.moveTo(center - const Offset(75, 0));
        await tester.pump();
        await mouse.moveTo(center);
        await tester.pump();

        await mouse.down(center);
        await tester.pump();
        await tester.pump(kLongPressTimeout);
        await mouse.up();
        await tester.pump();

        expect(heldCells, [secondRowThirdColumn]);
      });
    });

    group('given beds on the grid', () {
      testWidgets(
        'given a placed bed facing south, then both part textures are '
        'rendered',
        (tester) async {
          final puzzle = _puzzle.copyWith(
            cells: [
              const Cell(
                areaDefinitionId: 1,
                areaId: 1,
                objectType: ObjectType.bed,
                objectOrientation: CardinalDirection.south,
                objectPartIndex: 0,
              ),
              const Cell(areaDefinitionId: 1, areaId: 1),
              const Cell(areaDefinitionId: 1, areaId: 1),
              const Cell(areaDefinitionId: 1, areaId: 1),
              const Cell(
                areaDefinitionId: 1,
                areaId: 1,
                objectType: ObjectType.bed,
                objectOrientation: CardinalDirection.south,
                objectPartIndex: 1,
              ),
              const Cell(areaDefinitionId: 1, areaId: 1),
              const Cell(areaDefinitionId: 1, areaId: 1),
              Cell.empty,
            ],
          );

          await tester.pumpWidget(
            MaterialApp(
              home: SizedBox(
                width: 500,
                height: 300,
                child: PuzzleGridView(puzzle: puzzle),
              ),
            ),
          );

          final assetNames = tester
              .widgetList<Image>(find.byType(Image))
              .map(_assetNameOf);
          expect(
            assetNames,
            unorderedEquals([
              _bedPartAsset(CardinalDirection.south, 0),
              _bedPartAsset(CardinalDirection.south, 1),
            ]),
          );
        },
      );

      testWidgets('given a placed bed facing west, then its dedicated west '
          'textures are drawn without mirroring', (tester) async {
        final puzzle = _puzzle.copyWith(
          cells: [
            const Cell(
              areaDefinitionId: 1,
              areaId: 1,
              objectType: ObjectType.bed,
              objectOrientation: CardinalDirection.west,
              objectPartIndex: 1,
            ),
            const Cell(
              areaDefinitionId: 1,
              areaId: 1,
              objectType: ObjectType.bed,
              objectOrientation: CardinalDirection.west,
              objectPartIndex: 0,
            ),
            const Cell(areaDefinitionId: 1, areaId: 1),
            const Cell(areaDefinitionId: 1, areaId: 1),
            const Cell(areaDefinitionId: 1, areaId: 1),
            const Cell(areaDefinitionId: 1, areaId: 1),
            const Cell(areaDefinitionId: 1, areaId: 1),
            Cell.empty,
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: PuzzleGridView(puzzle: puzzle),
            ),
          ),
        );

        final assetNames = tester
            .widgetList<Image>(find.byType(Image))
            .map(_assetNameOf);
        expect(
          assetNames,
          unorderedEquals([
            _bedPartAsset(CardinalDirection.west, 0),
            _bedPartAsset(CardinalDirection.west, 1),
          ]),
        );
        expect(find.byType(Transform), findsNothing);
      });

      testWidgets(
        'given a bed placement cursor preview, then both part textures '
        'are shown at half opacity',
        (tester) async {
          const head = CellPosition(column: 0, row: 0);
          const foot = CellPosition(column: 0, row: 1);

          await tester.pumpWidget(
            MaterialApp(
              home: SizedBox(
                width: 500,
                height: 300,
                child: PuzzleGridView(
                  puzzle: _puzzle,
                  cursorPreview: CursorPreview({
                    head: CellCursorPreview(
                      placed: {
                        const ObjectPictureVisual(
                          ObjectType.bed,
                          orientation: CardinalDirection.south,
                          partIndex: 0,
                        ),
                      },
                    ),
                    foot: CellCursorPreview(
                      placed: {
                        const ObjectPictureVisual(
                          ObjectType.bed,
                          orientation: CardinalDirection.south,
                          partIndex: 1,
                        ),
                      },
                    ),
                  }),
                ),
              ),
            ),
          );

          final previewAssetNames = tester
              .widgetList<Image>(
                find.descendant(
                  of: find.byWidgetPredicate(
                    (widget) => widget is Opacity && widget.opacity == 0.5,
                  ),
                  matching: find.byType(Image),
                ),
              )
              .map(_assetNameOf);
          expect(
            previewAssetNames,
            unorderedEquals([
              _bedPartAsset(CardinalDirection.south, 0),
              _bedPartAsset(CardinalDirection.south, 1),
            ]),
          );
        },
      );
    });

    group('given edge objects on the grid', () {
      testWidgets('given a horizontal and a vertical window, then each is '
          'centered on its area edge, an eighth of a cell thick and not '
          'rotated', (tester) async {
        final puzzle = _puzzle.copyWith(
          edgeObjects: {
            const CellEdge.horizontal(columnIndex: 0, nextRowIndex: 0):
                ObjectType.window,
            const CellEdge.vertical(nextColumnIndex: 1, rowIndex: 0):
                ObjectType.window,
          },
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: PuzzleGridView(puzzle: puzzle),
            ),
          ),
        );

        final gridRect = tester.getRect(
          find.descendant(
            of: find.byType(PuzzleGridView),
            matching: find.byType(CustomPaint),
          ),
        );
        final cellSize = gridRect.width / puzzle.columnCount;

        expect(_horizontalWindowFinder, findsOneWidget);
        expect(_verticalWindowFinder, findsOneWidget);

        final horizontalRect = tester.getRect(_horizontalWindowFinder);
        expect(
          horizontalRect.center.dx,
          closeTo(gridRect.left + 0.5 * cellSize, 0.1),
        );
        expect(horizontalRect.center.dy, closeTo(gridRect.top, 0.1));
        expect(horizontalRect.width, closeTo(cellSize, 0.1));
        expect(horizontalRect.height, closeTo(cellSize / 8, 0.1));

        final verticalRect = tester.getRect(_verticalWindowFinder);
        expect(verticalRect.center.dx, closeTo(gridRect.left + cellSize, 0.1));
        expect(
          verticalRect.center.dy,
          closeTo(gridRect.top + 0.5 * cellSize, 0.1),
        );
        expect(verticalRect.width, closeTo(cellSize / 8, 0.1));
        expect(verticalRect.height, closeTo(cellSize, 0.1));
        expect(find.byType(RotatedBox), findsNothing);
      });

      testWidgets('given an edge object alongside a cell object, then the '
          'edge object is layered above area edges and below cell objects', (
        tester,
      ) async {
        final cells = [..._puzzle.cells];
        cells[0] = const Cell(
          areaDefinitionId: 1,
          areaId: 1,
          objectType: ObjectType.flower,
        );
        final puzzle = _puzzle.copyWith(
          cells: cells,
          edgeObjects: {
            const CellEdge.vertical(nextColumnIndex: 1, rowIndex: 0):
                ObjectType.window,
          },
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: PuzzleGridView(puzzle: puzzle),
            ),
          ),
        );

        final stack = tester.widget<Stack>(
          find.descendant(
            of: find.byType(PuzzleGridView),
            matching: find.byType(Stack),
          ),
        );
        final stackChildren = stack.children;

        bool containsWidget(Widget subtree, bool Function(Widget) test) {
          if (test(subtree)) return true;
          if (subtree case SingleChildRenderObjectWidget(:final child?)) {
            return containsWidget(child, test);
          }
          if (subtree is ProxyWidget) {
            return containsWidget(subtree.child, test);
          }
          return false;
        }

        final areaEdgesIndex = stackChildren.indexWhere(
          (child) => containsWidget(child, (widget) => widget is CustomPaint),
        );
        final windowIndex = stackChildren.indexWhere(
          (child) => containsWidget(child, (widget) => widget is WindowPicture),
        );
        final flowerIndex = stackChildren.indexWhere(
          (child) => containsWidget(
            child,
            (widget) =>
                widget is ObjectPicture &&
                widget.objectType == ObjectType.flower,
          ),
        );

        expect(areaEdgesIndex, greaterThanOrEqualTo(0));
        expect(windowIndex, greaterThan(areaEdgesIndex));
        expect(flowerIndex, greaterThan(windowIndex));
      });

      testWidgets('given horizontal and vertical cell edge placement cursor '
          'previews, then both are shown at half opacity without rotation', (
        tester,
      ) async {
        const topAreaEdge = CellEdge.horizontal(
          columnIndex: 0,
          nextRowIndex: 0,
        );
        const innerAreaEdge = CellEdge.vertical(
          nextColumnIndex: 1,
          rowIndex: 0,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: PuzzleGridView(
                puzzle: _puzzle,
                cursorPreview: CursorPreview(
                  const {},
                  cellEdges: {
                    topAreaEdge: const CellEdgeCursorPreview(
                      placed: ObjectType.window,
                    ),
                    innerAreaEdge: const CellEdgeCursorPreview(
                      placed: ObjectType.window,
                    ),
                  },
                ),
              ),
            ),
          ),
        );

        final halfOpacity = find.byWidgetPredicate(
          (widget) => widget is Opacity && widget.opacity == 0.5,
        );
        expect(
          find.descendant(of: halfOpacity, matching: _horizontalWindowFinder),
          findsOneWidget,
        );
        expect(
          find.descendant(of: halfOpacity, matching: _verticalWindowFinder),
          findsOneWidget,
        );
        expect(find.byType(RotatedBox), findsNothing);
      });

      testWidgets('given a cell edge replacement cursor preview, then the '
          'solid existing edge object is suppressed and the new one is '
          'shown at half opacity', (tester) async {
        const areaEdge = CellEdge.horizontal(columnIndex: 0, nextRowIndex: 0);
        final puzzle = _puzzle.copyWith(
          edgeObjects: {areaEdge: ObjectType.window},
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: PuzzleGridView(
                puzzle: puzzle,
                cursorPreview: CursorPreview(
                  const {},
                  cellEdges: {
                    areaEdge: const CellEdgeCursorPreview(
                      placed: ObjectType.window,
                      erased: ObjectType.window,
                    ),
                  },
                ),
              ),
            ),
          ),
        );

        expect(_horizontalWindowFinder, findsOneWidget);
        expect(
          find.descendant(
            of: find.byWidgetPredicate(
              (widget) => widget is Opacity && widget.opacity == 0.5,
            ),
            matching: _horizontalWindowFinder,
          ),
          findsOneWidget,
        );
      });

      testWidgets('given cell edges can be pointed at, when clicking just '
          'outside an outer area edge and dragging across an inner area edge, then only '
          'the initially clicked edge is reported', (tester) async {
        final pointedEdges = <CellEdge>[];
        await tester.pumpWidget(
          MaterialApp(
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 600,
                height: 400,
                child: PuzzleGridView(
                  puzzle: _puzzle,
                  onCellEdgePointed: pointedEdges.add,
                ),
              ),
            ),
          ),
        );

        final gridTopLeft = tester.getTopLeft(
          find.descendant(
            of: find.byType(PuzzleGridView),
            matching: find.byType(CustomPaint),
          ),
        );
        const cellSize = 100.0;
        final outsideTopAreaEdge = gridTopLeft + const Offset(50, -15);
        final innerVerticalAreaEdge = gridTopLeft + const Offset(cellSize, 50);

        final gesture = await tester.startGesture(outsideTopAreaEdge);
        await gesture.moveTo(innerVerticalAreaEdge);
        await gesture.up();

        expect(pointedEdges, [
          const CellEdge.horizontal(columnIndex: 0, nextRowIndex: 0),
        ]);
      });

      testWidgets(
        'given cell edges can be hovered, then hovering near an '
        'outer area edge from outside reports it and hovering away reports null',
        (tester) async {
          final hoveredEdges = <CellEdge?>[];
          await tester.pumpWidget(
            MaterialApp(
              home: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 600,
                  height: 400,
                  child: PuzzleGridView(
                    puzzle: _puzzle,
                    onHoveredCellEdge: hoveredEdges.add,
                  ),
                ),
              ),
            ),
          );

          final gridTopLeft = tester.getTopLeft(
            find.descendant(
              of: find.byType(PuzzleGridView),
              matching: find.byType(CustomPaint),
            ),
          );
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer();
          addTearDown(mouse.removePointer);

          await mouse.moveTo(gridTopLeft + const Offset(50, -15));
          await tester.pump();
          await mouse.moveTo(gridTopLeft + const Offset(50, 50));
          await tester.pump();

          expect(hoveredEdges, [
            const CellEdge.horizontal(columnIndex: 0, nextRowIndex: 0),
            null,
          ]);
        },
      );

      testWidgets('given a cell edge erase cursor preview, then the solid '
          'edge object is suppressed and drawn at half opacity without '
          'disturbing adjacent cell objects', (tester) async {
        const areaEdge = CellEdge.vertical(nextColumnIndex: 1, rowIndex: 0);
        final cells = [..._puzzle.cells];
        cells[0] = const Cell(
          areaDefinitionId: 1,
          areaId: 1,
          objectType: ObjectType.flower,
        );
        final puzzle = _puzzle.copyWith(
          cells: cells,
          edgeObjects: {areaEdge: ObjectType.window},
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: PuzzleGridView(
                puzzle: puzzle,
                cursorPreview: CursorPreview(
                  const {},
                  cellEdges: {
                    areaEdge: const CellEdgeCursorPreview(
                      erased: ObjectType.window,
                    ),
                  },
                ),
              ),
            ),
          ),
        );

        final halfOpacity = find.byWidgetPredicate(
          (widget) => widget is Opacity && widget.opacity == 0.5,
        );
        final flowerFinder = find.image(AssetImage(_flowerAsset));

        expect(_verticalWindowFinder, findsOneWidget);
        expect(
          find.descendant(of: halfOpacity, matching: _verticalWindowFinder),
          findsOneWidget,
        );
        expect(flowerFinder, findsOneWidget);
        expect(
          find.descendant(of: halfOpacity, matching: flowerFinder),
          findsNothing,
        );
      });

      testWidgets('given occupied cell edges and cells can both be targeted, '
          'then hovering and clicking within the narrow edge zone targets the '
          'edge object while cell interiors target cells', (tester) async {
        const innerWindowEdge = CellEdge.vertical(
          nextColumnIndex: 1,
          rowIndex: 0,
        );
        final puzzle = _puzzle.copyWith(
          edgeObjects: {innerWindowEdge: ObjectType.window},
        );
        final hoveredEdges = <CellEdge?>[];
        final hoveredCells = <CellPosition?>[];
        final pointedEdges = <CellEdge>[];
        final pointedCells = <CellPosition>[];

        await tester.pumpWidget(
          MaterialApp(
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 600,
                height: 400,
                child: PuzzleGridView(
                  puzzle: puzzle,
                  restrictedToOccupiedCellEdges: true,
                  onCellEdgePointed: pointedEdges.add,
                  onCellPointed: pointedCells.add,
                  onHoveredCellEdge: hoveredEdges.add,
                  onHoveredCell: hoveredCells.add,
                ),
              ),
            ),
          ),
        );

        final gridTopLeft = tester.getTopLeft(
          find.descendant(
            of: find.byType(PuzzleGridView),
            matching: find.byType(CustomPaint),
          ),
        );
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer();
        addTearDown(mouse.removePointer);

        // Hover within narrow zone of occupied edge (x = 92, y = 50)
        await mouse.moveTo(gridTopLeft + const Offset(92, 50));
        await tester.pump();
        // Hover cell interior (x = 50, y = 50)
        await mouse.moveTo(gridTopLeft + const Offset(50, 50));
        await tester.pump();

        expect(hoveredEdges, [innerWindowEdge, null]);
        expect(hoveredCells, [const CellPosition(column: 0, row: 0)]);

        // Click on the occupied edge and drag into the cell interior: only the
        // edge is reported.
        final edgeDrag = await tester.startGesture(
          gridTopLeft + const Offset(95, 50),
        );
        await edgeDrag.moveTo(gridTopLeft + const Offset(50, 50));
        await edgeDrag.up();

        expect(pointedEdges, [innerWindowEdge]);
        expect(pointedCells, isEmpty);

        // Click in cell interior and drag to neighboring cell: cells are
        // reported, not cell edges.
        final cellDrag = await tester.startGesture(
          gridTopLeft + const Offset(50, 50),
        );
        await cellDrag.moveTo(gridTopLeft + const Offset(150, 50));
        await cellDrag.up();

        expect(pointedEdges, [innerWindowEdge]);
        expect(pointedCells, [
          const CellPosition(column: 0, row: 0),
          const CellPosition(column: 1, row: 0),
        ]);
      });
    });

    group('given light and dark cell backgrounds', () {
      const darkArea = AreaDefinition(
        id: 1,
        name: 'Keller',
        texture: AreaTexture('obsidian'),
      );
      const lightArea = AreaDefinition(
        id: 2,
        name: 'Terrasse',
        texture: AreaTexture('schnee'),
      );
      const anna = Person(
        id: 1,
        name: 'Anna',
        gender: Gender.woman,
        skin: Skin.defaultSkin,
        isVictim: false,
      );
      const berta = Person(
        id: 2,
        name: 'Berta',
        gender: Gender.woman,
        skin: Skin.defaultSkin,
        isVictim: false,
      );
      const darkCell = CellPosition(column: 0, row: 0);
      const lightCell = CellPosition(column: 1, row: 0);

      RgbaPixels solidPixels(int red, int green, int blue) => RgbaPixels(
        width: 2,
        height: 2,
        bytes: Uint8List.fromList([
          for (var pixel = 0; pixel < 4; pixel++) ...[red, green, blue, 255],
        ]),
      );

      final contrastPuzzle = Puzzle(
        id: 'contrast',
        name: 'Kontrast',
        columnCount: 2,
        rowCount: 1,
        cells: const [
          Cell(areaDefinitionId: 1, areaId: 1),
          Cell(areaDefinitionId: 2, areaId: 2),
        ],
        areaDefinitions: const [darkArea, lightArea],
        persons: const [anna, berta],
        status: PuzzleStatus.unchecked,
      );

      CellBrightnessCache createCache({
        Map<String, RgbaPixels> objectPixels = const {},
      }) => CellBrightnessCache(
        areaTexturePixels: {
          darkArea.texture: solidPixels(20, 18, 29),
          lightArea.texture: solidPixels(245, 250, 250),
        },
        objectPixelsByAssetPath: objectPixels,
      );

      testWidgets('candidate marks use light text on dark cells and dark text '
          'on light cells', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: CellBrightnessScope(
              cache: createCache(),
              child: SizedBox(
                width: 400,
                height: 300,
                child: PuzzleGridView(
                  puzzle: contrastPuzzle,
                  candidateMarks: {
                    darkCell: const [anna],
                    lightCell: const [berta],
                  },
                ),
              ),
            ),
          ),
        );

        final darkCellMark = tester.widget<Text>(find.text('A'));
        final lightCellMark = tester.widget<Text>(find.text('B'));
        final onSurface = Theme.of(tester.element(find.byType(PuzzleGridView)))
            .colorScheme
            .onSurface;

        expect(darkCellMark.style?.color, Colors.white);
        expect(lightCellMark.style?.color, onSurface);
      });

      testWidgets('candidate mark cursor previews match the cell contrast '
          'variant', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: CellBrightnessScope(
              cache: createCache(),
              child: SizedBox(
                width: 400,
                height: 300,
                child: PuzzleGridView(
                  puzzle: contrastPuzzle,
                  cursorPreview: CursorPreview({
                    darkCell: CellCursorPreview(
                      placed: {const CandidateInitialVisual(1)},
                    ),
                    lightCell: CellCursorPreview(
                      placed: {const CandidateInitialVisual(2)},
                    ),
                  }),
                ),
              ),
            ),
          ),
        );

        final darkPreview = tester.widget<Text>(find.text('A'));
        final lightPreview = tester.widget<Text>(find.text('B'));
        final onSurface = Theme.of(tester.element(find.byType(PuzzleGridView)))
            .colorScheme
            .onSurface;

        expect(darkPreview.style?.color, Colors.white);
        expect(lightPreview.style?.color, onSurface);
      });

      testWidgets('exclusion marks and their cursor previews use light strokes '
          'on dark cells and dark strokes on light cells', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: CellBrightnessScope(
              cache: createCache(),
              child: SizedBox(
                width: 400,
                height: 300,
                child: PuzzleGridView(
                  puzzle: contrastPuzzle,
                  exclusionMarks: {darkCell},
                  cursorPreview: CursorPreview({
                    lightCell: CellCursorPreview(
                      placed: {const ExclusionIconVisual()},
                    ),
                  }),
                ),
              ),
            ),
          ),
        );

        final marks = tester
            .widgetList<ExclusionMark>(find.byType(ExclusionMark))
            .toList();
        final onSurface = Theme.of(tester.element(find.byType(PuzzleGridView)))
            .colorScheme
            .onSurface;

        expect(marks, hasLength(2));
        expect(marks.map((mark) => mark.color), [Colors.white, onSurface]);
      });

      testWidgets('blocked cells use a light tint on dark cells and a dark '
          'tint on light cells', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: CellBrightnessScope(
              cache: createCache(),
              child: SizedBox(
                width: 400,
                height: 300,
                child: PuzzleGridView(
                  puzzle: contrastPuzzle,
                  blockedCells: {darkCell, lightCell},
                ),
              ),
            ),
          ),
        );

        final shades = tester
            .widgetList<ColoredBox>(
              find.descendant(
                of: find.byType(PuzzleGridView),
                matching: find.byType(ColoredBox),
              ),
            )
            .map((box) => box.color)
            .toList();
        final onSurface = Theme.of(tester.element(find.byType(PuzzleGridView)))
            .colorScheme
            .onSurface;

        expect(shades, [
          Colors.white.withValues(alpha: 0.4),
          onSurface.withValues(alpha: 0.4),
        ]);
      });

      testWidgets('cells with an object use the composited brightness for '
          'marks and blocked cells', (tester) async {
        final puzzleWithObjects = contrastPuzzle.copyWith(
          cells: const [
            Cell(
              areaDefinitionId: 1,
              areaId: 1,
              objectType: ObjectType.glowstone,
            ),
            Cell(
              areaDefinitionId: 2,
              areaId: 2,
              objectType: ObjectType.enderChest,
            ),
          ],
        );
        final cache = createCache(
          objectPixels: {
            objectAssetPath(ObjectType.glowstone.defaultVariant): solidPixels(
              240,
              225,
              180,
            ),
            objectAssetPath(ObjectType.enderChest.defaultVariant): solidPixels(
              20,
              25,
              30,
            ),
          },
        );

        await tester.pumpWidget(
          MaterialApp(
            home: CellBrightnessScope(
              cache: cache,
              child: SizedBox(
                width: 400,
                height: 300,
                child: PuzzleGridView(
                  puzzle: puzzleWithObjects,
                  exclusionMarks: {darkCell, lightCell},
                ),
              ),
            ),
          ),
        );

        final marks = tester
            .widgetList<ExclusionMark>(find.byType(ExclusionMark))
            .toList();
        final onSurface = Theme.of(tester.element(find.byType(PuzzleGridView)))
            .colorScheme
            .onSurface;

        expect(marks.map((mark) => mark.color), [onSurface, Colors.white]);
      });
    });
  });
}
