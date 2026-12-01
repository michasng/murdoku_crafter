import 'package:flutter/gestures.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_maker/src/connected_textures/index.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/map/index.dart';
import 'package:murdoku_maker/src/view/index.dart';

const _bedroom = AreaDefinition(
  id: 1,
  name: 'Schlafzimmer',
  texture: AreaTexture.woodPlanks,
);
const _hall = AreaDefinition(id: 2, name: 'Flur', texture: AreaTexture.sand);

/// A 4 by 2 puzzle with two bedroom patches split by a hall column and one
/// empty cell.
final _puzzle = Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: 4,
  rowCount: 2,
  cells: [
    Cell(areaDefinitionId: 1),
    Cell(areaDefinitionId: 2),
    Cell(areaDefinitionId: 1),
    Cell(areaDefinitionId: 1),
    Cell(areaDefinitionId: 1),
    Cell(areaDefinitionId: 2),
    Cell(areaDefinitionId: 1),
    Cell.empty,
  ],
  areaDefinitions: [_bedroom, _hall],
  characters: [],
  status: PuzzleStatus.unchecked,
);

const _firstCell = CellPosition(column: 0, row: 0);
const _secondRowThirdColumn = CellPosition(column: 2, row: 1);

void main() {
  group('MapView', () {
    Future<void> showMap(WidgetTester tester, {required Size size}) =>
        tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: SizedBox.fromSize(
                size: size,
                child: MapView(puzzle: _puzzle),
              ),
            ),
          ),
        );

    testWidgets('then rows and columns are numbered from 1', (tester) async {
      await showMap(tester, size: const Size(500, 300));

      expect(find.text('1'), findsNWidgets(2));
      expect(find.text('2'), findsNWidgets(2));
      expect(find.text('3'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('then every area is labelled', (tester) async {
      await showMap(tester, size: const Size(500, 300));

      expect(find.text('Schlafzimmer 1'), findsOneWidget);
      expect(find.text('Flur'), findsOneWidget);
      expect(find.text('Schlafzimmer 2'), findsOneWidget);
    });

    testWidgets('given no texture images, then each area patch is filled '
        'with a plain color', (tester) async {
      await showMap(tester, size: const Size(500, 300));

      final context = tester.element(find.byType(MapView));
      final fillColor = Theme.of(context).colorScheme.surfaceContainerHighest;
      expect(
        find.descendant(
          of: find.byType(MapView),
          matching: find.byType(CustomPaint),
        ),
        paints
          ..path(color: fillColor)
          ..path(color: fillColor)
          ..path(color: fillColor),
      );
    });

    testWidgets('given a wide space, then cells stay square', (tester) async {
      await showMap(tester, size: const Size(500, 300));

      final mapSize = tester.getSize(
        find.descendant(
          of: find.byType(MapView),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(mapSize, const Size(300, 150));
    });

    testWidgets('then the cells are centered in the view', (tester) async {
      await showMap(tester, size: const Size(600, 400));

      final map = tester.getRect(
        find.descendant(
          of: find.byType(MapView),
          matching: find.byType(CustomPaint),
        ),
      );
      final view = tester.getRect(find.byType(MapView));
      expect(map.left - view.left, view.right - map.right);
      expect(map.top - view.top, view.bottom - map.bottom);
    });

    group('given a tall space', () {
      Future<Rect> showTallMap(
        WidgetTester tester, {
        AlignmentGeometry? alignment,
      }) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 500,
                height: 500,
                child: alignment == null
                    ? MapView(puzzle: _puzzle)
                    : MapView(puzzle: _puzzle, alignment: alignment),
              ),
            ),
          ),
        );
        final mapFinder = find.descendant(
          of: find.byType(MapView),
          matching: find.byType(CustomPaint),
        );
        return tester.getRect(mapFinder);
      }

      testWidgets('when aligned top-center, then the map touches the top and '
          'is horizontally centered', (tester) async {
        final map = await showTallMap(tester, alignment: Alignment.topCenter);
        final space = tester.getRect(find.byType(MapView));

        expect(map.top - space.top, closeTo(500 / 6, 0.001));
        expect(map.left - space.left, closeTo(space.right - map.right, 0.001));
      });

      testWidgets('when no alignment is given, then the map is centered', (
        tester,
      ) async {
        final map = await showTallMap(tester);
        final space = tester.getRect(find.byType(MapView));

        expect(map.top - space.top, closeTo(500 / 6 + 500 / 6, 0.001));
      });
    });

    group('given objects, placements and exclusion marks', () {
      const anton = Character(
        id: 0,
        name: 'Anton',
        gender: Gender.man,
        avatar: Avatar.standard,
        isVictim: false,
      );

      Future<void> showFurnishedMap(WidgetTester tester) {
        final cells = [..._puzzle.cells];
        cells[0] = const Cell(
          areaDefinitionId: 1,
          objectType: ObjectType.chair,
        );
        cells[1] = const Cell(
          areaDefinitionId: 2,
          objectType: ObjectType.plant,
        );
        return tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: MapView(
                puzzle: _puzzle.copyWith(cells: cells),
                placements: {_firstCell: anton},
                exclusionMarks: {
                  CellPosition(column: 2, row: 0),
                  CellPosition(column: 0, row: 1),
                },
              ),
            ),
          ),
        );
      }

      testWidgets('then each object is drawn', (tester) async {
        await showFurnishedMap(tester);

        final objectTypes = tester
            .widgetList<ObjectPicture>(find.byType(ObjectPicture))
            .map((picture) => picture.objectType);
        expect(
          objectTypes,
          unorderedEquals([ObjectType.chair, ObjectType.plant]),
        );
      });

      testWidgets('then each placed character shows its avatar and initial', (
        tester,
      ) async {
        await showFurnishedMap(tester);

        expect(find.byType(AvatarPicture), findsOneWidget);
        expect(find.text('A'), findsOneWidget);
      });

      testWidgets('then each exclusion mark is shown', (tester) async {
        await showFurnishedMap(tester);

        expect(find.byIcon(Icons.close), findsNWidgets(2));
      });
    });

    testWidgets('given placed characters are decorated, then each is shown '
        'with its decoration', (tester) async {
      const anton = Character(
        id: 0,
        name: 'Anton',
        gender: Gender.man,
        avatar: .standard,
        isVictim: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 500,
            height: 300,
            child: MapView(
              puzzle: _puzzle,
              placements: {_firstCell: anton},
              decoratePlacedCharacter: (character, cellSizePixels, token) =>
                  KeyedSubtree(key: ValueKey(character.name), child: token),
            ),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('Anton')),
          matching: find.byType(AvatarPicture),
        ),
        findsOneWidget,
      );
    });

    testWidgets('given candidate marks, then their initials are shown', (
      tester,
    ) async {
      const characters = [
        Character(
          id: 0,
          name: 'Anton',
          gender: Gender.man,
          avatar: .standard,
          isVictim: false,
        ),
        Character(
          id: 1,
          name: 'Bianka',
          gender: Gender.woman,
          avatar: .standard,
          isVictim: false,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 500,
            height: 300,
            child: MapView(
              puzzle: _puzzle,
              candidateMarks: {_firstCell: characters},
            ),
          ),
        ),
      );

      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.byType(AvatarPicture), findsNothing);
    });

    group('given a candidate mark place preview', () {
      const anton = Character(
        id: 0,
        name: 'Anton',
        gender: Gender.man,
        avatar: Avatar.standard,
        isVictim: false,
      );
      const bianka = Character(
        id: 1,
        name: 'Bianka',
        gender: Gender.woman,
        avatar: Avatar.standard,
        isVictim: false,
      );
      final puzzle = _puzzle.copyWith(characters: [anton, bianka]);

      Future<void> showMap(
        WidgetTester tester, {
        Map<CellPosition, List<Character>> candidateMarks = const {},
        CursorPreview cursorPreview = CursorPreview.none,
      }) => tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 500,
              height: 300,
              child: MapView(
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
        await showMap(
          tester,
          cursorPreview: CursorPreview({
            _secondRowThirdColumn: CellCursorPreview(
              placed: {const CandidateInitialVisual(1)},
            ),
          }),
        );
        final previewTopLeft = tester.getTopLeft(find.text('B'));
        final previewSize = tester.getSize(find.text('B'));

        await showMap(
          tester,
          candidateMarks: {
            _secondRowThirdColumn: [bianka],
          },
        );

        expect(previewTopLeft, tester.getTopLeft(find.text('B')));
        expect(previewSize, tester.getSize(find.text('B')));
      });

      testWidgets('given other persons\' solid marks beneath, then the '
          'preview takes the next slot', (tester) async {
        await showMap(
          tester,
          candidateMarks: {
            _secondRowThirdColumn: [anton],
          },
          cursorPreview: CursorPreview({
            _secondRowThirdColumn: CellCursorPreview(
              placed: {const CandidateInitialVisual(1)},
            ),
          }),
        );
        final previewTopLeft = tester.getTopLeft(find.text('B'));

        await showMap(
          tester,
          candidateMarks: {
            _secondRowThirdColumn: [anton, bianka],
          },
        );

        expect(previewTopLeft, tester.getTopLeft(find.text('B')));
      });
    });

    group('given a cursor preview on objects', () {
      /// A one-bedroom puzzle drawn from [rows]: `1` a bedroom floor
      /// cell, `T` a table, `C` a carpet, `S` a chair.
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
                  objectType: ObjectType.table,
                ),
                'C' => Cell(
                  areaDefinitionId: _bedroom.id,
                  objectType: ObjectType.carpet,
                ),
                'S' => Cell(
                  areaDefinitionId: _bedroom.id,
                  objectType: ObjectType.chair,
                ),
                _ => Cell(areaDefinitionId: _bedroom.id),
              },
        ],
        areaDefinitions: const [_bedroom],
        characters: const [],
        status: PuzzleStatus.unchecked,
      );

      Future<void> showMap(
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
              child: MapView(
                puzzle: puzzle,
                cursorPreview: cursorPreview,
                objectTexture: const ConnectedObjectTexture(),
              ),
            ),
          ),
        ),
      );

      Iterable<BytesLoader> assetLoaders(WidgetTester tester) => tester
          .widgetList<SvgPicture>(find.byType(SvgPicture))
          .map((picture) => picture.bytesLoader);

      const hovered = CellPosition(column: 1, row: 1);
      const westOfHovered = CellPosition(column: 0, row: 1);

      testWidgets('given a table west of the hovered cell, then the '
          'preview shows the hovered table\'s west variant while the '
          'neighbor keeps its east variant', (tester) async {
        await showMap(
          tester,
          puzzle: puzzleFromRows(['111', 'TT1', '111']),
          cursorPreview: CursorPreview({
            hovered: CellCursorPreview(
              erased: {const ObjectPictureVisual(ObjectType.table)},
            ),
          }),
        );

        expect(
          assetLoaders(tester),
          unorderedEquals([
            const SvgAssetLoader('assets/objects/table/01000000.svg'),
            const SvgAssetLoader('assets/objects/table/00010000.svg'),
          ]),
        );
      });

      testWidgets('given a carpet west of the hovered cell, then the '
          'preview shows the hovered carpet\'s west variant', (tester) async {
        await showMap(
          tester,
          puzzle: puzzleFromRows(['111', 'CC1', '111']),
          cursorPreview: CursorPreview({
            hovered: CellCursorPreview(
              erased: {const ObjectPictureVisual(ObjectType.carpet)},
            ),
          }),
        );

        expect(
          assetLoaders(tester),
          unorderedEquals([
            const SvgAssetLoader('assets/objects/carpet/01000000.svg'),
            const SvgAssetLoader('assets/objects/carpet/00010000.svg'),
          ]),
        );
      });

      testWidgets('given a chair at the hovered cell, then the preview '
          'shows the chair\'s plain picture', (tester) async {
        await showMap(
          tester,
          puzzle: puzzleFromRows(['111', 'SS1', '111']),
          cursorPreview: CursorPreview({
            hovered: CellCursorPreview(
              erased: {const ObjectPictureVisual(ObjectType.chair)},
            ),
          }),
        );

        expect(
          assetLoaders(tester),
          unorderedEquals([
            const SvgAssetLoader('assets/objects/chair.svg'),
            const SvgAssetLoader('assets/objects/chair.svg'),
          ]),
        );
      });

      testWidgets('given a place preview, then the preview keeps showing '
          'the plain per-type picture', (tester) async {
        await showMap(
          tester,
          puzzle: puzzleFromRows(['111', 'TS1', '111']),
          cursorPreview: CursorPreview({
            hovered: CellCursorPreview(
              placed: {const ObjectPictureVisual(ObjectType.table)},
            ),
          }),
        );

        expect(
          assetLoaders(tester),
          unorderedEquals([
            const SvgAssetLoader('assets/objects/table/00000000.svg'),
            const SvgAssetLoader('assets/objects/chair.svg'),
            const SvgAssetLoader('assets/objects/table/00000000.svg'),
          ]),
        );
      });

      testWidgets('given a multi-cell place preview, then every previewed '
          'cell draws its placed visual at half opacity', (tester) async {
        await showMap(
          tester,
          puzzle: puzzleFromRows(['111', '111', '111']),
          cursorPreview: CursorPreview({
            westOfHovered: CellCursorPreview(
              placed: {const ObjectPictureVisual(ObjectType.chair)},
            ),
            hovered: CellCursorPreview(
              placed: {const ObjectPictureVisual(ObjectType.plant)},
            ),
          }),
        );

        final opacities = tester
            .widgetList<Opacity>(find.byType(Opacity))
            .map((opacity) => opacity.opacity);
        expect(opacities, [0.5, 0.5]);
        final mapRect = tester.getRect(
          find.descendant(
            of: find.byType(MapView),
            matching: find.byType(CustomPaint),
          ),
        );
        Offset centerOf(CellPosition position) =>
            mapRect.topLeft +
            Offset(
              (position.column + 0.5) * mapRect.width / 3,
              (position.row + 0.5) * mapRect.height / 3,
            );
        BytesLoader loaderAt(CellPosition position) => tester
            .widgetList<SvgPicture>(find.byType(SvgPicture))
            .singleWhere(
              (picture) => tester
                  .getRect(find.byWidget(picture))
                  .contains(centerOf(position)),
            )
            .bytesLoader;
        expect(
          loaderAt(westOfHovered),
          const SvgAssetLoader('assets/objects/chair.svg'),
        );
        expect(
          loaderAt(hovered),
          const SvgAssetLoader('assets/objects/plant.svg'),
        );
      });

      testWidgets('given a multi-cell erase preview, then every erased cell '
          'suppresses its solid visual and draws it at half opacity', (
        tester,
      ) async {
        await showMap(
          tester,
          puzzle: puzzleFromRows(['111', 'TT1', '11S']),
          cursorPreview: CursorPreview({
            westOfHovered: CellCursorPreview(
              erased: {const ObjectPictureVisual(ObjectType.table)},
            ),
            hovered: CellCursorPreview(
              erased: {const ObjectPictureVisual(ObjectType.table)},
            ),
          }),
        );

        final previewPictures = tester
            .widgetList<SvgPicture>(
              find.descendant(
                of: find.byType(Opacity),
                matching: find.byType(SvgPicture),
              ),
            )
            .map((picture) => picture.bytesLoader);
        expect(
          previewPictures,
          unorderedEquals([
            const SvgAssetLoader('assets/objects/table/01000000.svg'),
            const SvgAssetLoader('assets/objects/table/00010000.svg'),
          ]),
        );
        expect(
          assetLoaders(tester),
          unorderedEquals([
            const SvgAssetLoader('assets/objects/table/01000000.svg'),
            const SvgAssetLoader('assets/objects/table/00010000.svg'),
            const SvgAssetLoader('assets/objects/chair.svg'),
          ]),
        );
      });

      testWidgets('given a cell with both a place and an erase preview '
          'alongside another erased cell, then both erased solid visuals are '
          'suppressed and all preview visuals are drawn at half opacity', (
        tester,
      ) async {
        await showMap(
          tester,
          puzzle: puzzleFromRows(['111', 'TT1', '111']),
          cursorPreview: CursorPreview({
            westOfHovered: CellCursorPreview(
              erased: {const ObjectPictureVisual(ObjectType.table)},
            ),
            hovered: CellCursorPreview(
              placed: {const ObjectPictureVisual(ObjectType.chair)},
              erased: {const ObjectPictureVisual(ObjectType.table)},
            ),
          }),
        );

        final previewPictures = tester
            .widgetList<SvgPicture>(
              find.descendant(
                of: find.byType(Opacity),
                matching: find.byType(SvgPicture),
              ),
            )
            .map((picture) => picture.bytesLoader);
        expect(
          previewPictures,
          unorderedEquals([
            const SvgAssetLoader('assets/objects/table/01000000.svg'),
            const SvgAssetLoader('assets/objects/table/00010000.svg'),
            const SvgAssetLoader('assets/objects/chair.svg'),
          ]),
        );
        expect(assetLoaders(tester), hasLength(3));
      });

      testWidgets('when the erase cursor moves to another cell, then the '
          'preview shows that cell\'s variant', (tester) async {
        final puzzle = puzzleFromRows(['111', 'TT1', '111']);
        CellPosition? hoveredCell;
        await tester.pumpWidget(
          MaterialApp(
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 500,
                height: 300,
                child: StatefulBuilder(
                  builder: (context, setState) => MapView(
                    puzzle: puzzle,
                    cursorPreview: switch (hoveredCell) {
                      null => CursorPreview.none,
                      final cell => switch (puzzle.cellAt(cell).objectType) {
                        null => CursorPreview.none,
                        final objectType => CursorPreview({
                          cell: CellCursorPreview(
                            erased: {ObjectPictureVisual(objectType)},
                          ),
                        }),
                      },
                    },
                    objectTexture: const ConnectedObjectTexture(),
                    onHoveredCell: (cell) => setState(() => hoveredCell = cell),
                  ),
                ),
              ),
            ),
          ),
        );
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer();
        addTearDown(mouse.removePointer);

        Rect mapRect() => tester.getRect(
          find.descendant(
            of: find.byType(MapView),
            matching: find.byType(CustomPaint),
          ),
        );
        Offset centerOf(CellPosition position) =>
            mapRect().topLeft +
            Offset(
              (position.column + 0.5) * mapRect().width / 3,
              (position.row + 0.5) * mapRect().height / 3,
            );

        BytesLoader previewLoaderAt(CellPosition position) => tester
            .widgetList<SvgPicture>(find.byType(SvgPicture))
            .singleWhere(
              (picture) => tester
                  .getRect(find.byWidget(picture))
                  .contains(centerOf(position)),
            )
            .bytesLoader;

        await mouse.moveTo(centerOf(hovered));
        await tester.pump();

        expect(
          previewLoaderAt(hovered),
          const SvgAssetLoader('assets/objects/table/00010000.svg'),
        );

        await mouse.moveTo(centerOf(const CellPosition(column: 0, row: 1)));
        await tester.pump();

        expect(
          previewLoaderAt(const CellPosition(column: 0, row: 1)),
          const SvgAssetLoader('assets/objects/table/01000000.svg'),
        );
      });
    });

    group('given cells can be tapped and held', () {
      late List<CellPosition> tappedCells;
      late List<CellPosition> heldCells;

      setUp(() {
        tappedCells = [];
        heldCells = [];
      });

      Future<Offset> showTappableMap(WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 500,
                height: 300,
                child: MapView(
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
                of: find.byType(MapView),
                matching: find.byType(CustomPaint),
              ),
            ) +
            const Offset(187.5, 112.5);
      }

      testWidgets('when a cell is tapped, then it is reported as tapped', (
        tester,
      ) async {
        final center = await showTappableMap(tester);

        await tester.tapAt(center);

        expect(tappedCells, [_secondRowThirdColumn]);
        expect(heldCells, isEmpty);
      });

      testWidgets('when a cell is long pressed, then it is reported as held', (
        tester,
      ) async {
        final center = await showTappableMap(tester);

        await tester.longPressAt(center);

        expect(heldCells, [_secondRowThirdColumn]);
        expect(tappedCells, isEmpty);
      });

      testWidgets('when a cell is clicked secondarily, then it is not '
          'reported', (tester) async {
        final center = await showTappableMap(tester);

        await tester.tapAt(center, buttons: kSecondaryButton);

        expect(tappedCells, isEmpty);
        expect(heldCells, isEmpty);
      });
    });

    group('given cells can be pointed at', () {
      late List<CellPosition> pointedCells;

      setUp(() => pointedCells = []);

      Future<void> showPointableMap(WidgetTester tester) => tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 600,
              height: 400,
              child: MapView(puzzle: _puzzle, onCellPointed: pointedCells.add),
            ),
          ),
        ),
      );

      Offset centerOf(WidgetTester tester, CellPosition position) {
        final mapTopLeft = tester.getTopLeft(
          find.descendant(
            of: find.byType(MapView),
            matching: find.byType(CustomPaint),
          ),
        );
        const cellSizePixels = 100.0;
        return mapTopLeft +
            Offset(
              (position.column + 0.5) * cellSizePixels,
              (position.row + 0.5) * cellSizePixels,
            );
      }

      testWidgets('when a cell is tapped, then it is reported', (tester) async {
        await showPointableMap(tester);

        await tester.tapAt(centerOf(tester, _secondRowThirdColumn));

        expect(pointedCells, [_secondRowThirdColumn]);
      });

      testWidgets('when a cell is tapped twice, then it is reported twice', (
        tester,
      ) async {
        await showPointableMap(tester);

        await tester.tapAt(centerOf(tester, _firstCell));
        await tester.tapAt(centerOf(tester, _firstCell));

        expect(pointedCells, [_firstCell, _firstCell]);
      });

      for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
        testWidgets(
          'when dragged with $kind, then each cell is reported once',
          (tester) async {
            await showPointableMap(tester);
            final gesture = await tester.startGesture(
              centerOf(tester, _firstCell),
              kind: kind,
            );

            for (var step = 1; step <= 8; step++) {
              await gesture.moveBy(const Offset(25, 0));
            }
            await gesture.up();

            expect(pointedCells, [
              _firstCell,
              const CellPosition(column: 1, row: 0),
              const CellPosition(column: 2, row: 0),
            ]);
          },
        );
      }

      testWidgets('when dragged fast, then the cells passed are reported', (
        tester,
      ) async {
        await showPointableMap(tester);
        final gesture = await tester.startGesture(centerOf(tester, _firstCell));

        await gesture.moveBy(const Offset(200, 0));
        await gesture.up();

        expect(pointedCells, [
          _firstCell,
          const CellPosition(column: 1, row: 0),
          const CellPosition(column: 2, row: 0),
        ]);
      });

      testWidgets('when dragged outside the map, then nothing is reported', (
        tester,
      ) async {
        await showPointableMap(tester);
        final gesture = await tester.startGesture(centerOf(tester, _firstCell));

        await gesture.moveBy(const Offset(0, -100));
        await gesture.up();

        expect(pointedCells, [_firstCell]);
      });

      for (final (:buttons, :name) in [
        (buttons: kSecondaryButton, name: 'right'),
        (buttons: kMiddleMouseButton, name: 'middle'),
      ]) {
        testWidgets('when dragged with the $name mouse button, then nothing is '
            'reported', (tester) async {
          await showPointableMap(tester);
          final gesture = await tester.startGesture(
            centerOf(tester, _firstCell),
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
      const anton = Character(
        id: 0,
        name: 'Anton',
        gender: Gender.man,
        avatar: Avatar.standard,
        isVictim: false,
      );
      final puzzle = _puzzle.copyWith(characters: [anton]);
      late List<CellPosition> tappedCells;
      late List<CellPosition> heldCells;

      setUp(() {
        tappedCells = [];
        heldCells = [];
      });

      Future<Offset> showHoverableMap(WidgetTester tester) async {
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
                    builder: (context, setState) => MapView(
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
                of: find.byType(MapView),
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
        final center = await showHoverableMap(tester);
        final mouse = await hoverMouse(tester, center);
        await mouse.moveTo(center - const Offset(75, 0));
        await tester.pump();
        await mouse.moveTo(center);
        await tester.pump();

        await mouse.down(center);
        await tester.pump();
        await mouse.up();
        await tester.pump();

        expect(tappedCells, [_secondRowThirdColumn]);
      });

      testWidgets('when the mouse holds the hovered cell, then the hold is '
          'reported', (tester) async {
        final center = await showHoverableMap(tester);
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

        expect(heldCells, [_secondRowThirdColumn]);
      });
    });

    group('given beds on the map', () {
      testWidgets('given a placed bed facing south, then both part SVGs are '
          'rendered', (tester) async {
        final puzzle = _puzzle.copyWith(
          cells: [
            const Cell(
              areaDefinitionId: 1,
              objectType: ObjectType.bed,
              objectOrientation: CardinalDirection.south,
              objectPartIndex: 0,
            ),
            const Cell(areaDefinitionId: 1),
            const Cell(areaDefinitionId: 1),
            const Cell(areaDefinitionId: 1),
            const Cell(
              areaDefinitionId: 1,
              objectType: ObjectType.bed,
              objectOrientation: CardinalDirection.south,
              objectPartIndex: 1,
            ),
            const Cell(areaDefinitionId: 1),
            const Cell(areaDefinitionId: 1),
            Cell.empty,
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: MapView(
                puzzle: puzzle,
                objectTexture: const ConnectedObjectTexture(),
              ),
            ),
          ),
        );

        final loaders = tester
            .widgetList<SvgPicture>(find.byType(SvgPicture))
            .map((picture) => picture.bytesLoader);
        expect(
          loaders,
          unorderedEquals([
            const SvgAssetLoader('assets/objects/bed/south_0.svg'),
            const SvgAssetLoader('assets/objects/bed/south_1.svg'),
          ]),
        );
      });

      testWidgets('given a placed bed facing west, then east part SVGs are '
          'mirrored horizontally', (tester) async {
        final puzzle = _puzzle.copyWith(
          cells: [
            const Cell(
              areaDefinitionId: 1,
              objectType: ObjectType.bed,
              objectOrientation: CardinalDirection.west,
              objectPartIndex: 1,
            ),
            const Cell(
              areaDefinitionId: 1,
              objectType: ObjectType.bed,
              objectOrientation: CardinalDirection.west,
              objectPartIndex: 0,
            ),
            const Cell(areaDefinitionId: 1),
            const Cell(areaDefinitionId: 1),
            const Cell(areaDefinitionId: 1),
            const Cell(areaDefinitionId: 1),
            const Cell(areaDefinitionId: 1),
            Cell.empty,
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: MapView(
                puzzle: puzzle,
                objectTexture: const ConnectedObjectTexture(),
              ),
            ),
          ),
        );

        final loaders = tester
            .widgetList<SvgPicture>(find.byType(SvgPicture))
            .map((picture) => picture.bytesLoader);
        expect(
          loaders,
          unorderedEquals([
            const SvgAssetLoader('assets/objects/bed/east_0.svg'),
            const SvgAssetLoader('assets/objects/bed/east_1.svg'),
          ]),
        );
        final flippedTransforms = tester
            .widgetList<Transform>(find.byType(Transform))
            .where((transform) => transform.transform.storage[0] == -1.0);
        expect(flippedTransforms, hasLength(2));
      });

      testWidgets('given a bed placement cursor preview, then both part SVGs '
          'are shown at half opacity', (tester) async {
        const head = CellPosition(column: 0, row: 0);
        const foot = CellPosition(column: 0, row: 1);

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: MapView(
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

        final previewLoaders = tester
            .widgetList<SvgPicture>(
              find.descendant(
                of: find.byWidgetPredicate(
                  (widget) => widget is Opacity && widget.opacity == 0.5,
                ),
                matching: find.byType(SvgPicture),
              ),
            )
            .map((picture) => picture.bytesLoader);
        expect(
          previewLoaders,
          unorderedEquals([
            const SvgAssetLoader('assets/objects/bed/south_0.svg'),
            const SvgAssetLoader('assets/objects/bed/south_1.svg'),
          ]),
        );
      });
    });

    group('given border objects on the map', () {
      testWidgets('given a horizontal window and a vertical door, then both '
          'are centered on their wall edges and the vertical door is rotated '
          '90 degrees', (tester) async {
        final puzzle = _puzzle.copyWith(
          borderObjects: {
            const BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 0):
                ObjectType.window,
            const BorderEdge.vertical(nextColumnIndex: 1, rowIndex: 0):
                ObjectType.door,
          },
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: MapView(puzzle: puzzle),
            ),
          ),
        );

        final mapRect = tester.getRect(
          find.descendant(
            of: find.byType(MapView),
            matching: find.byType(CustomPaint),
          ),
        );
        final cellSize = mapRect.width / puzzle.columnCount;

        final windowFinder = find.byWidgetPredicate(
          (widget) =>
              widget is SvgPicture &&
              widget.bytesLoader ==
                  const SvgAssetLoader('assets/objects/window.svg'),
        );
        final doorFinder = find.byWidgetPredicate(
          (widget) =>
              widget is SvgPicture &&
              widget.bytesLoader ==
                  const SvgAssetLoader('assets/objects/door.svg'),
        );

        expect(windowFinder, findsOneWidget);
        expect(doorFinder, findsOneWidget);

        final windowRect = tester.getRect(windowFinder);
        expect(
          windowRect.center.dx,
          closeTo(mapRect.left + 0.5 * cellSize, 0.1),
        );
        expect(windowRect.center.dy, closeTo(mapRect.top, 0.1));
        expect(windowRect.width, closeTo(cellSize, 0.1));
        expect(
          find.ancestor(of: windowFinder, matching: find.byType(RotatedBox)),
          findsNothing,
        );

        final doorRect = tester.getRect(doorFinder);
        expect(doorRect.center.dx, closeTo(mapRect.left + cellSize, 0.1));
        expect(doorRect.center.dy, closeTo(mapRect.top + 0.5 * cellSize, 0.1));
        expect(doorRect.height, closeTo(cellSize, 0.1));
        final rotatedBox = tester.widget<RotatedBox>(
          find.ancestor(of: doorFinder, matching: find.byType(RotatedBox)),
        );
        expect(rotatedBox.quarterTurns, 1);
      });

      testWidgets('given a border object alongside a cell object, then the '
          'border object is layered above walls and below cell objects', (
        tester,
      ) async {
        final cells = [..._puzzle.cells];
        cells[0] = const Cell(
          areaDefinitionId: 1,
          objectType: ObjectType.chair,
        );
        final puzzle = _puzzle.copyWith(
          cells: cells,
          borderObjects: {
            const BorderEdge.vertical(nextColumnIndex: 1, rowIndex: 0):
                ObjectType.door,
          },
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: MapView(puzzle: puzzle),
            ),
          ),
        );

        final stack = tester.widget<Stack>(
          find.descendant(
            of: find.byType(MapView),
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

        final wallsIndex = stackChildren.indexWhere(
          (child) => containsWidget(child, (widget) => widget is CustomPaint),
        );
        final doorIndex = stackChildren.indexWhere(
          (child) => containsWidget(
            child,
            (widget) =>
                widget is ObjectPicture && widget.objectType == ObjectType.door,
          ),
        );
        final chairIndex = stackChildren.indexWhere(
          (child) => containsWidget(
            child,
            (widget) =>
                widget is ObjectPicture &&
                widget.objectType == ObjectType.chair,
          ),
        );

        expect(wallsIndex, greaterThanOrEqualTo(0));
        expect(doorIndex, greaterThan(wallsIndex));
        expect(chairIndex, greaterThan(doorIndex));
      });

      testWidgets('given horizontal and vertical border edge placement cursor '
          'previews, then both are shown at half opacity and the vertical one '
          'is rotated 90 degrees', (tester) async {
        const topWall = BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 0);
        const innerWall = BorderEdge.vertical(nextColumnIndex: 1, rowIndex: 0);

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: MapView(
                puzzle: _puzzle,
                cursorPreview: CursorPreview(
                  const {},
                  borderEdges: {
                    topWall: const BorderEdgeCursorPreview(
                      placed: ObjectType.window,
                    ),
                    innerWall: const BorderEdgeCursorPreview(
                      placed: ObjectType.door,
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
        final windowPreview = find.descendant(
          of: halfOpacity,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is SvgPicture &&
                widget.bytesLoader ==
                    const SvgAssetLoader('assets/objects/window.svg'),
          ),
        );
        final doorPreview = find.descendant(
          of: halfOpacity,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is SvgPicture &&
                widget.bytesLoader ==
                    const SvgAssetLoader('assets/objects/door.svg'),
          ),
        );

        expect(windowPreview, findsOneWidget);
        expect(doorPreview, findsOneWidget);
        expect(
          find.ancestor(of: windowPreview, matching: find.byType(RotatedBox)),
          findsNothing,
        );
        final rotatedBox = tester.widget<RotatedBox>(
          find.ancestor(of: doorPreview, matching: find.byType(RotatedBox)),
        );
        expect(rotatedBox.quarterTurns, 1);
      });

      testWidgets('given a border edge replacement cursor preview, then the '
          'solid existing border object is suppressed and the new one is '
          'shown at half opacity', (tester) async {
        const wall = BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 0);
        final puzzle = _puzzle.copyWith(
          borderObjects: {wall: ObjectType.window},
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: MapView(
                puzzle: puzzle,
                cursorPreview: CursorPreview(
                  const {},
                  borderEdges: {
                    wall: const BorderEdgeCursorPreview(
                      placed: ObjectType.door,
                      erased: ObjectType.window,
                    ),
                  },
                ),
              ),
            ),
          ),
        );

        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is SvgPicture &&
                widget.bytesLoader ==
                    const SvgAssetLoader('assets/objects/window.svg'),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byWidgetPredicate(
              (widget) => widget is Opacity && widget.opacity == 0.5,
            ),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is SvgPicture &&
                  widget.bytesLoader ==
                      const SvgAssetLoader('assets/objects/door.svg'),
            ),
          ),
          findsOneWidget,
        );
      });

      testWidgets('given border edges can be pointed at, when clicking just '
          'outside an outer wall and dragging across an inner wall, then only '
          'the initially clicked edge is reported', (tester) async {
        final pointedEdges = <BorderEdge>[];
        await tester.pumpWidget(
          MaterialApp(
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 600,
                height: 400,
                child: MapView(
                  puzzle: _puzzle,
                  onBorderEdgePointed: pointedEdges.add,
                ),
              ),
            ),
          ),
        );

        final mapTopLeft = tester.getTopLeft(
          find.descendant(
            of: find.byType(MapView),
            matching: find.byType(CustomPaint),
          ),
        );
        const cellSize = 100.0;
        final outsideTopWall = mapTopLeft + const Offset(50, -15);
        final innerVerticalWall = mapTopLeft + const Offset(cellSize, 50);

        final gesture = await tester.startGesture(outsideTopWall);
        await gesture.moveTo(innerVerticalWall);
        await gesture.up();

        expect(pointedEdges, [
          const BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 0),
        ]);
      });

      testWidgets('given border edges can be hovered, then hovering near an '
          'outer wall from outside reports it and hovering away reports null', (
        tester,
      ) async {
        final hoveredEdges = <BorderEdge?>[];
        await tester.pumpWidget(
          MaterialApp(
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 600,
                height: 400,
                child: MapView(
                  puzzle: _puzzle,
                  onHoveredBorderEdge: hoveredEdges.add,
                ),
              ),
            ),
          ),
        );

        final mapTopLeft = tester.getTopLeft(
          find.descendant(
            of: find.byType(MapView),
            matching: find.byType(CustomPaint),
          ),
        );
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer();
        addTearDown(mouse.removePointer);

        await mouse.moveTo(mapTopLeft + const Offset(50, -15));
        await tester.pump();
        await mouse.moveTo(mapTopLeft + const Offset(50, 50));
        await tester.pump();

        expect(hoveredEdges, [
          const BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 0),
          null,
        ]);
      });

      testWidgets('given a border edge erase cursor preview, then the solid '
          'border object is suppressed and drawn at half opacity without '
          'disturbing adjacent cell objects', (tester) async {
        const wall = BorderEdge.vertical(nextColumnIndex: 1, rowIndex: 0);
        final cells = [..._puzzle.cells];
        cells[0] = const Cell(
          areaDefinitionId: 1,
          objectType: ObjectType.chair,
        );
        final puzzle = _puzzle.copyWith(
          cells: cells,
          borderObjects: {wall: ObjectType.door},
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SizedBox(
              width: 500,
              height: 300,
              child: MapView(
                puzzle: puzzle,
                cursorPreview: CursorPreview(
                  const {},
                  borderEdges: {
                    wall: const BorderEdgeCursorPreview(
                      erased: ObjectType.door,
                    ),
                  },
                ),
              ),
            ),
          ),
        );

        final doorFinder = find.byWidgetPredicate(
          (widget) =>
              widget is SvgPicture &&
              widget.bytesLoader ==
                  const SvgAssetLoader('assets/objects/door.svg'),
        );
        final halfOpacity = find.byWidgetPredicate(
          (widget) => widget is Opacity && widget.opacity == 0.5,
        );
        final chairFinder = find.byWidgetPredicate(
          (widget) =>
              widget is SvgPicture &&
              widget.bytesLoader ==
                  const SvgAssetLoader('assets/objects/chair.svg'),
        );

        expect(doorFinder, findsOneWidget);
        expect(
          find.descendant(of: halfOpacity, matching: doorFinder),
          findsOneWidget,
        );
        expect(chairFinder, findsOneWidget);
        expect(
          find.descendant(of: halfOpacity, matching: chairFinder),
          findsNothing,
        );
      });

      testWidgets('given occupied border edges and cells can both be targeted, '
          'then hovering and clicking within the narrow edge zone targets the '
          'border object while cell interiors target cells', (tester) async {
        const innerDoorEdge = BorderEdge.vertical(
          nextColumnIndex: 1,
          rowIndex: 0,
        );
        final puzzle = _puzzle.copyWith(
          borderObjects: {innerDoorEdge: ObjectType.door},
        );
        final hoveredEdges = <BorderEdge?>[];
        final hoveredCells = <CellPosition?>[];
        final pointedEdges = <BorderEdge>[];
        final pointedCells = <CellPosition>[];

        await tester.pumpWidget(
          MaterialApp(
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 600,
                height: 400,
                child: MapView(
                  puzzle: puzzle,
                  onlyOccupiedBorderEdges: true,
                  onBorderEdgePointed: pointedEdges.add,
                  onCellPointed: pointedCells.add,
                  onHoveredBorderEdge: hoveredEdges.add,
                  onHoveredCell: hoveredCells.add,
                ),
              ),
            ),
          ),
        );

        final mapTopLeft = tester.getTopLeft(
          find.descendant(
            of: find.byType(MapView),
            matching: find.byType(CustomPaint),
          ),
        );
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer();
        addTearDown(mouse.removePointer);

        // Hover within narrow zone of occupied edge (x = 92, y = 50)
        await mouse.moveTo(mapTopLeft + const Offset(92, 50));
        await tester.pump();
        // Hover cell interior (x = 50, y = 50)
        await mouse.moveTo(mapTopLeft + const Offset(50, 50));
        await tester.pump();

        expect(hoveredEdges, [innerDoorEdge, null]);
        expect(hoveredCells, [const CellPosition(column: 0, row: 0)]);

        // Click on the occupied edge and drag into the cell interior: only the
        // edge is reported.
        final edgeDrag = await tester.startGesture(
          mapTopLeft + const Offset(95, 50),
        );
        await edgeDrag.moveTo(mapTopLeft + const Offset(50, 50));
        await edgeDrag.up();

        expect(pointedEdges, [innerDoorEdge]);
        expect(pointedCells, isEmpty);

        // Click in cell interior and drag to neighboring cell: cells are
        // reported, not border edges.
        final cellDrag = await tester.startGesture(
          mapTopLeft + const Offset(50, 50),
        );
        await cellDrag.moveTo(mapTopLeft + const Offset(150, 50));
        await cellDrag.up();

        expect(pointedEdges, [innerDoorEdge]);
        expect(pointedCells, [
          const CellPosition(column: 0, row: 0),
          const CellPosition(column: 1, row: 0),
        ]);
      });
    });
  });
}
