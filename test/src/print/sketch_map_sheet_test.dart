import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/map/index.dart';
import 'package:murdoku_crafter/src/print/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import '../create_test_puzzle.dart';
import '../multi_cell_variant_of.dart';

const _sheetKey = ValueKey('sheet');
const _grayChannelTolerance = 0;

PaintPatternPredicate _line(Offset start, Offset end, {double? strokeWidth}) =>
    (method, arguments) {
      if (method != #drawLine) return false;
      final paint = arguments[2] as Paint;
      return arguments[0] == start &&
          arguments[1] == end &&
          paint.color == Colors.black &&
          (strokeWidth == null || paint.strokeWidth == strokeWidth);
    };

PaintPatternPredicate _rect(
  Rect rect,
  PaintingStyle style, {
  double? strokeWidth,
}) => (method, arguments) {
  if (method != #drawRect) return false;
  final paint = arguments[1] as Paint;
  return arguments[0] == rect &&
      paint.style == style &&
      (strokeWidth == null || paint.strokeWidth == strokeWidth);
};

PaintPatternPredicate _ellipse(Rect bounds, PaintingStyle style) =>
    (method, arguments) =>
        method == #drawRRect &&
        arguments[0] ==
            RRect.fromRectXY(bounds, bounds.width / 2, bounds.height / 2) &&
        (arguments[1] as Paint).style == style;

bool _anyEllipse(Symbol method, List<dynamic> arguments) =>
    method == #drawRRect;

Cell _cell({
  ObjectType? type,
  ObjectVariant? variant,
  CardinalDirection? orientation,
  int? partIndex,
}) => Cell(
  roomDefinitionId: 0,
  objectType: type,
  objectVariant: variant,
  objectOrientation: orientation,
  objectPartIndex: partIndex,
);

void main() {
  group('SketchMapSheet', () {
    final puzzle = createTestPuzzle(id: '1', name: 'Villa');

    Future<void> showSheet(
      WidgetTester tester,
      List<({int ordinal, Puzzle puzzle})> entries,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(
        SketchMapSheet.widthPoints,
        SketchMapSheet.heightPoints,
      );
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(AppPalette.terracottaSand),
          home: Scaffold(
            body: RepaintBoundary(
              key: _sheetKey,
              child: SketchMapSheet(entries: entries),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder mapFinder() => find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter != null,
    );

    RenderBox mapBox(WidgetTester tester, int index) =>
        tester.renderObject<RenderBox>(mapFinder().at(index));

    Future<void> showPuzzle(WidgetTester tester, Puzzle shown) =>
        showSheet(tester, [(ordinal: 1, puzzle: shown)]);

    group('when showing one puzzle', () {
      testWidgets('shows ordinal and name above the map', (tester) async {
        await showPuzzle(tester, puzzle);

        expect(find.text('1. Villa'), findsOneWidget);
        expect(
          tester.getBottomLeft(find.text('1. Villa')).dy,
          lessThanOrEqualTo(tester.getTopLeft(mapFinder()).dy),
        );
      });

      testWidgets('omits textures, room names, and line numbers', (
        tester,
      ) async {
        await showPuzzle(tester, puzzle);

        expect(find.byType(MapView), findsNothing);
        expect(find.text('Wald'), findsNothing);
        expect(find.text('1'), findsNothing);
      });

      testWidgets('draws only black and gray on a white page', (tester) async {
        final withObjects = puzzle
            .withCellAt(
              const CellPosition(column: 0, row: 0),
              _cell(type: ObjectType.barrel),
            )
            .withCellAt(
              const CellPosition(column: 1, row: 0),
              _cell(type: ObjectType.flower),
            )
            .copyWith(
              borderObjects: {
                const BorderEdge.vertical(nextColumnIndex: 2, rowIndex: 1):
                    ObjectType.window,
              },
            );
        await showPuzzle(tester, withObjects);

        final colorfulPixelCount = await tester.runAsync(() async {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(_sheetKey),
          );
          final image = await boundary.toImage();
          final bytes = (await image.toByteData())!;
          var count = 0;
          for (var offset = 0; offset < bytes.lengthInBytes; offset += 4) {
            final red = bytes.getUint8(offset);
            final green = bytes.getUint8(offset + 1);
            final blue = bytes.getUint8(offset + 2);
            if ((red - green).abs() > _grayChannelTolerance ||
                (green - blue).abs() > _grayChannelTolerance) {
              count++;
            }
          }
          return count;
        });

        expect(colorfulPixelCount, 0);
      });
    });

    group('when showing two puzzles', () {
      testWidgets('stacks them vertically with their own ordinals', (
        tester,
      ) async {
        await showSheet(tester, [
          (ordinal: 3, puzzle: puzzle),
          (ordinal: 4, puzzle: puzzle.copyWith(name: 'Schloss')),
        ]);

        expect(find.text('3. Villa'), findsOneWidget);
        expect(find.text('4. Schloss'), findsOneWidget);
        expect(mapFinder(), findsNWidgets(2));
        expect(
          tester.getTopLeft(find.text('4. Schloss')).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(mapFinder().first).dy),
        );
      });
    });

    group('when painting the map', () {
      testWidgets('draws thin grid lines and bold room borders', (
        tester,
      ) async {
        await showPuzzle(tester, puzzle);

        final size = mapBox(tester, 0).size;
        final cellSize = size.width / puzzle.columnCount;
        expect(
          mapBox(tester, 0),
          paints
            ..something(
              _rect(
                Rect.fromLTWH(0, 0, cellSize, cellSize),
                PaintingStyle.stroke,
                strokeWidth: cellSize * 0.02,
              ),
            )
            ..something(
              _line(
                Offset.zero,
                Offset(0, cellSize),
                strokeWidth: cellSize * 0.08,
              ),
            ),
        );
      });

      testWidgets('draws the outer map boundary', (tester) async {
        await showPuzzle(tester, puzzle);

        final width = mapBox(tester, 0).size.width;
        expect(
          mapBox(tester, 0),
          paints..something(
            _line(Offset(width, 0.75 * width), Offset(width, width)),
          ),
        );
      });

      testWidgets('draws a bold border between two rooms', (tester) async {
        final twoRooms = puzzle
            .copyWith(
              roomDefinitions: [
                ...puzzle.roomDefinitions,
                const RoomDefinition(
                  id: 1,
                  name: 'Keller',
                  texture: RoomTexture.defaultTexture,
                ),
              ],
            )
            .withCellAt(
              const CellPosition(column: 3, row: 3),
              const Cell(roomDefinitionId: 1),
            );
        await showPuzzle(tester, twoRooms);

        final cellSize = mapBox(tester, 0).size.width / 4;
        expect(
          mapBox(tester, 0),
          paints..something(
            _line(
              Offset(3 * cellSize, 3 * cellSize),
              Offset(3 * cellSize, 4 * cellSize),
              strokeWidth: cellSize * 0.08,
            ),
          ),
        );
      });

      testWidgets('grays out a non-occupiable cell without an ellipse', (
        tester,
      ) async {
        final withBarrel = puzzle.withCellAt(
          const CellPosition(column: 1, row: 2),
          _cell(type: ObjectType.barrel),
        );
        await showPuzzle(tester, withBarrel);

        final cellSize = mapBox(tester, 0).size.width / 4;
        expect(
          mapBox(tester, 0),
          paints..something(
            _rect(
              Rect.fromLTWH(cellSize, 2 * cellSize, cellSize, cellSize),
              PaintingStyle.fill,
            ),
          ),
        );
        expect(mapBox(tester, 0), isNot(paints..something(_anyEllipse)));
      });

      testWidgets('grays out both cells of a large chest', (tester) async {
        final variant = multiCellVariantOf(ObjectType.chest);
        final withChest = puzzle
            .withCellAt(
              const CellPosition(column: 1, row: 1),
              _cell(
                type: ObjectType.chest,
                variant: variant,
                orientation: ObjectType.defaultOrientation,
                partIndex: 0,
              ),
            )
            .withCellAt(
              const CellPosition(column: 2, row: 1),
              _cell(
                type: ObjectType.chest,
                variant: variant,
                orientation: ObjectType.defaultOrientation,
                partIndex: 1,
              ),
            );
        await showPuzzle(tester, withChest);

        final cellSize = mapBox(tester, 0).size.width / 4;
        expect(
          mapBox(tester, 0),
          paints
            ..something(
              _rect(
                Rect.fromLTWH(cellSize, cellSize, cellSize, cellSize),
                PaintingStyle.fill,
              ),
            )
            ..something(
              _rect(
                Rect.fromLTWH(2 * cellSize, cellSize, cellSize, cellSize),
                PaintingStyle.fill,
              ),
            ),
        );
        expect(mapBox(tester, 0), isNot(paints..something(_anyEllipse)));
      });

      testWidgets('draws an ellipse over a single-cell occupiable object', (
        tester,
      ) async {
        final withFlower = puzzle.withCellAt(
          const CellPosition(column: 2, row: 0),
          _cell(type: ObjectType.flower),
        );
        await showPuzzle(tester, withFlower);

        final cellSize = mapBox(tester, 0).size.width / 4;
        expect(
          mapBox(tester, 0),
          paints..something(
            _ellipse(
              Rect.fromLTWH(2 * cellSize, 0, cellSize, cellSize),
              PaintingStyle.stroke,
            ),
          ),
        );
      });

      testWidgets('draws one ellipse over the whole footprint of a bed', (
        tester,
      ) async {
        final bedVariant = ObjectType.bed.defaultVariant;
        final withBed = puzzle
            .withCellAt(
              const CellPosition(column: 1, row: 1),
              _cell(
                type: ObjectType.bed,
                variant: bedVariant,
                orientation: CardinalDirection.south,
                partIndex: 0,
              ),
            )
            .withCellAt(
              const CellPosition(column: 1, row: 2),
              _cell(
                type: ObjectType.bed,
                variant: bedVariant,
                orientation: CardinalDirection.south,
                partIndex: 1,
              ),
            );
        await showPuzzle(tester, withBed);

        final cellSize = mapBox(tester, 0).size.width / 4;
        expect(
          mapBox(tester, 0),
          paints..something(
            _ellipse(
              Rect.fromLTWH(cellSize, cellSize, cellSize, 2 * cellSize),
              PaintingStyle.stroke,
            ),
          ),
        );
      });

      testWidgets('draws a horizontal ellipse over a rotated bed', (
        tester,
      ) async {
        final bedVariant = ObjectType.bed.defaultVariant;
        final withBed = puzzle
            .withCellAt(
              const CellPosition(column: 0, row: 1),
              _cell(
                type: ObjectType.bed,
                variant: bedVariant,
                orientation: CardinalDirection.east,
                partIndex: 0,
              ),
            )
            .withCellAt(
              const CellPosition(column: 1, row: 1),
              _cell(
                type: ObjectType.bed,
                variant: bedVariant,
                orientation: CardinalDirection.east,
                partIndex: 1,
              ),
            );
        await showPuzzle(tester, withBed);

        final cellSize = mapBox(tester, 0).size.width / 4;
        final ellipse = Rect.fromLTWH(0, cellSize, 2 * cellSize, cellSize);
        expect(
          mapBox(tester, 0),
          paints..something(_ellipse(ellipse, PaintingStyle.stroke)),
        );
      });

      testWidgets('draws a narrow ellipse centered on a window edge', (
        tester,
      ) async {
        final withWindow = puzzle.copyWith(
          borderObjects: {
            const BorderEdge.horizontal(columnIndex: 1, nextRowIndex: 2):
                ObjectType.window,
          },
        );
        await showPuzzle(tester, withWindow);

        final cellSize = mapBox(tester, 0).size.width / 4;
        final center = Offset(1.5 * cellSize, 2 * cellSize);
        final windowEllipse = Rect.fromCenter(
          center: center,
          width: cellSize * 0.6,
          height: cellSize * 0.2,
        );
        expect(
          mapBox(tester, 0),
          paints
            ..something(_ellipse(windowEllipse, PaintingStyle.fill))
            ..something(_ellipse(windowEllipse, PaintingStyle.stroke)),
        );
      });

      testWidgets('draws a vertical ellipse over a vertical window edge', (
        tester,
      ) async {
        final withWindow = puzzle.copyWith(
          borderObjects: {
            const BorderEdge.vertical(nextColumnIndex: 2, rowIndex: 1):
                ObjectType.window,
          },
        );
        await showPuzzle(tester, withWindow);

        final cellSize = mapBox(tester, 0).size.width / 4;
        final windowEllipse = Rect.fromCenter(
          center: Offset(2 * cellSize, 1.5 * cellSize),
          width: cellSize * 0.2,
          height: cellSize * 0.6,
        );
        expect(
          mapBox(tester, 0),
          paints..something(_ellipse(windowEllipse, PaintingStyle.stroke)),
        );
      });
    });
  });
}
