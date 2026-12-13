import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

const _bedroom = RoomDefinition(
  id: 1,
  name: 'Schlafzimmer',
  texture: RoomTexture('bretter_eiche'),
);
const _hall = RoomDefinition(id: 2, name: 'Flur', texture: RoomTexture('sand'));

/// A 3x2 map:
///   col 0   col 1   col 2
/// r0: [1]     [1]     [2]
/// r1: [1]   [empty] [empty]
final _puzzle = Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: 3,
  rowCount: 2,
  cells: const [
    Cell(roomDefinitionId: 1),
    Cell(roomDefinitionId: 1),
    Cell(roomDefinitionId: 2),
    Cell(roomDefinitionId: 1),
    Cell.empty,
    Cell.empty,
  ],
  roomDefinitions: const [_bedroom, _hall],
  characters: const [],
  status: PuzzleStatus.unchecked,
);

void main() {
  group('BorderEdge', () {
    group('when querying touching cells', () {
      test('given a horizontal inner edge, then it touches the cells north and '
          'south of it', () {
        const edge = BorderEdge.horizontal(columnIndex: 1, nextRowIndex: 1);

        expect(
          edge.touchingCells(_puzzle),
          unorderedEquals([
            const CellPosition(column: 1, row: 0),
            const CellPosition(column: 1, row: 1),
          ]),
        );
      });

      test('given a horizontal northern outer edge, then it touches only the '
          'top cell', () {
        const edge = BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 0);

        expect(edge.touchingCells(_puzzle), [
          const CellPosition(column: 0, row: 0),
        ]);
      });

      test('given a horizontal southern outer edge, then it touches only the '
          'bottom cell', () {
        const edge = BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 2);

        expect(edge.touchingCells(_puzzle), [
          const CellPosition(column: 0, row: 1),
        ]);
      });

      test('given a vertical inner edge, then it touches the cells west and '
          'east of it', () {
        const edge = BorderEdge.vertical(nextColumnIndex: 2, rowIndex: 0);

        expect(
          edge.touchingCells(_puzzle),
          unorderedEquals([
            const CellPosition(column: 1, row: 0),
            const CellPosition(column: 2, row: 0),
          ]),
        );
      });

      test('given a vertical western outer edge, then it touches only the '
          'leftmost cell', () {
        const edge = BorderEdge.vertical(nextColumnIndex: 0, rowIndex: 1);

        expect(edge.touchingCells(_puzzle), [
          const CellPosition(column: 0, row: 1),
        ]);
      });

      test('given a vertical eastern outer edge, then it touches only the '
          'rightmost cell', () {
        const edge = BorderEdge.vertical(nextColumnIndex: 3, rowIndex: 0);

        expect(edge.touchingCells(_puzzle), [
          const CellPosition(column: 2, row: 0),
        ]);
      });
    });

    group('when checking wall status', () {
      test('given an inner edge between two different rooms, then it is a '
          'wall', () {
        const edge = BorderEdge.vertical(nextColumnIndex: 2, rowIndex: 0);

        expect(edge.isWallOn(_puzzle), isTrue);
      });

      test(
        'given an inner edge inside the same room, then it is not a wall',
        () {
          const verticalSameRoom = BorderEdge.vertical(
            nextColumnIndex: 1,
            rowIndex: 0,
          );
          const horizontalSameRoom = BorderEdge.horizontal(
            columnIndex: 0,
            nextRowIndex: 1,
          );

          expect(verticalSameRoom.isWallOn(_puzzle), isFalse);
          expect(horizontalSameRoom.isWallOn(_puzzle), isFalse);
        },
      );

      test('given an outer edge bordering a room and the map edge, then it is '
          'a wall', () {
        const northOuter = BorderEdge.horizontal(
          columnIndex: 0,
          nextRowIndex: 0,
        );
        const eastOuter = BorderEdge.vertical(nextColumnIndex: 3, rowIndex: 0);

        expect(northOuter.isWallOn(_puzzle), isTrue);
        expect(eastOuter.isWallOn(_puzzle), isTrue);
      });

      test('given an edge between a room and an empty cell, then it is a '
          'wall', () {
        const horizontalEdge = BorderEdge.horizontal(
          columnIndex: 1,
          nextRowIndex: 1,
        );
        const verticalEdge = BorderEdge.vertical(
          nextColumnIndex: 1,
          rowIndex: 1,
        );

        expect(horizontalEdge.isWallOn(_puzzle), isTrue);
        expect(verticalEdge.isWallOn(_puzzle), isTrue);
      });

      test('given an edge with no room on either side, then it is not a '
          'wall', () {
        const betweenEmptyCells = BorderEdge.vertical(
          nextColumnIndex: 2,
          rowIndex: 1,
        );
        const emptyToOutside = BorderEdge.horizontal(
          columnIndex: 1,
          nextRowIndex: 2,
        );

        expect(betweenEmptyCells.isWallOn(_puzzle), isFalse);
        expect(emptyToOutside.isWallOn(_puzzle), isFalse);
      });

      test('given an out-of-bounds edge, then it is not a wall', () {
        const outOfBoundsHorizontal = BorderEdge.horizontal(
          columnIndex: 3,
          nextRowIndex: 0,
        );
        const outOfBoundsVertical = BorderEdge.vertical(
          nextColumnIndex: 0,
          rowIndex: 2,
        );

        expect(outOfBoundsHorizontal.isWallOn(_puzzle), isFalse);
        expect(outOfBoundsVertical.isWallOn(_puzzle), isFalse);
      });
    });

    group('when querying axis alignment', () {
      test('given a horizontal edge, then it belongs only to its column', () {
        const edge = BorderEdge.horizontal(columnIndex: 2, nextRowIndex: 1);

        expect(edge.alignedColumn, 2);
        expect(edge.alignedRow, isNull);
      });

      test('given a vertical edge, then it belongs only to its row', () {
        const edge = BorderEdge.vertical(nextColumnIndex: 2, rowIndex: 1);

        expect(edge.alignedRow, 1);
        expect(edge.alignedColumn, isNull);
      });
    });

    group('when querying midpoint', () {
      test('given a horizontal edge, then its midpoint lies at the center of '
          'the column on the row boundary', () {
        const edge = BorderEdge.horizontal(columnIndex: 2, nextRowIndex: 1);

        expect(edge.midpoint, (column: 2.5, row: 1.0));
      });

      test('given a vertical edge, then its midpoint lies on the column '
          'boundary at the center of the row', () {
        const edge = BorderEdge.vertical(nextColumnIndex: 2, rowIndex: 1);

        expect(edge.midpoint, (column: 2.0, row: 1.5));
      });
    });

    group('when querying surrounding edges', () {
      test('given a cell position, then it returns its north, south, west, '
          'and east edges', () {
        expect(
          BorderEdge.surrounding(const CellPosition(column: 2, row: 1)),
          unorderedEquals(const [
            BorderEdge.horizontal(columnIndex: 2, nextRowIndex: 1),
            BorderEdge.horizontal(columnIndex: 2, nextRowIndex: 2),
            BorderEdge.vertical(nextColumnIndex: 2, rowIndex: 1),
            BorderEdge.vertical(nextColumnIndex: 3, rowIndex: 1),
          ]),
        );
      });
    });

    test('given edges with the same orientation and coordinates, then they '
        'are equal and have the same hash code', () {
      const first = BorderEdge.horizontal(columnIndex: 1, nextRowIndex: 2);
      const second = BorderEdge.horizontal(columnIndex: 1, nextRowIndex: 2);
      const verticalSameCoords = BorderEdge.vertical(
        nextColumnIndex: 1,
        rowIndex: 2,
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first, isNot(verticalSameCoords));
    });
  });
}
