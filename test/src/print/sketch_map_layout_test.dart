import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/print/index.dart';

import '../create_test_puzzle.dart';
import '../multi_cell_variant_of.dart';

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
  group('SketchMapLayout', () {
    final puzzle = createTestPuzzle(id: '1', name: 'Villa');

    group('given cells inside and outside rooms', () {
      test('includes only cells that belong to a room in gridCells', () {
        final withGap = puzzle.withCellAt(
          const CellPosition(column: 0, row: 0),
          const Cell(),
        );

        final layout = SketchMapLayout.fromPuzzle(withGap);

        expect(layout.gridCells, hasLength(15));
        expect(
          layout.gridCells,
          isNot(contains(const CellPosition(column: 0, row: 0))),
        );
      });
    });

    group('given two rooms', () {
      test('includes outer map boundaries and edges between rooms', () {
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

        final layout = SketchMapLayout.fromPuzzle(twoRooms);

        expect(
          layout.roomBorderEdges,
          containsAll([
            (Offset.zero, const Offset(0, 1)),
            (const Offset(4, 3), const Offset(4, 4)),
            (const Offset(3, 3), const Offset(3, 4)),
            (const Offset(3, 3), const Offset(4, 3)),
          ]),
        );
      });
    });

    group('given non-occupiable objects', () {
      test('collects single-cell and multi-cell non-occupiable positions', () {
        final chestVariant = multiCellVariantOf(ObjectType.chest);
        final withObjects = puzzle
            .withCellAt(
              const CellPosition(column: 1, row: 2),
              _cell(type: ObjectType.barrel),
            )
            .withCellAt(
              const CellPosition(column: 1, row: 1),
              _cell(
                type: ObjectType.chest,
                variant: chestVariant,
                orientation: ObjectType.defaultOrientation,
                partIndex: 0,
              ),
            )
            .withCellAt(
              const CellPosition(column: 2, row: 1),
              _cell(
                type: ObjectType.chest,
                variant: chestVariant,
                orientation: ObjectType.defaultOrientation,
                partIndex: 1,
              ),
            )
            .withCellAt(
              const CellPosition(column: 0, row: 0),
              _cell(type: ObjectType.flower),
            );

        final layout = SketchMapLayout.fromPuzzle(withObjects);

        expect(layout.blockedCells, [
          const CellPosition(column: 1, row: 1),
          const CellPosition(column: 2, row: 1),
          const CellPosition(column: 1, row: 2),
        ]);
      });
    });

    group('given occupiable objects', () {
      test('computes unit bounds for a single-cell occupiable object', () {
        final withFlower = puzzle
            .withCellAt(
              const CellPosition(column: 2, row: 0),
              _cell(type: ObjectType.flower),
            )
            .withCellAt(
              const CellPosition(column: 1, row: 2),
              _cell(type: ObjectType.barrel),
            );

        final layout = SketchMapLayout.fromPuzzle(withFlower);

        expect(layout.occupiableObjectBounds, [
          const Rect.fromLTRB(2, 0, 3, 1),
        ]);
      });

      test('combines a vertical bed into one bounding rect', () {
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

        final layout = SketchMapLayout.fromPuzzle(withBed);

        expect(layout.occupiableObjectBounds, [
          const Rect.fromLTRB(1, 1, 2, 3),
        ]);
      });

      test('combines a horizontal rotated bed into one bounding rect', () {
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

        final layout = SketchMapLayout.fromPuzzle(withBed);

        expect(layout.occupiableObjectBounds, [
          const Rect.fromLTRB(0, 1, 2, 2),
        ]);
      });
    });

    group('given border objects', () {
      test('collects horizontal and vertical border object edges', () {
        const horizontal = BorderEdge.horizontal(
          columnIndex: 1,
          nextRowIndex: 2,
        );
        const vertical = BorderEdge.vertical(nextColumnIndex: 2, rowIndex: 1);
        const ignored = BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 1);
        final withBorders = puzzle.copyWith(
          borderObjects: {
            horizontal: ObjectType.window,
            vertical: ObjectType.window,
            ignored: ObjectType.barrel,
          },
        );

        final layout = SketchMapLayout.fromPuzzle(withBorders);

        expect(layout.borderObjectEdges, [horizontal, vertical]);
      });
    });
  });
}
