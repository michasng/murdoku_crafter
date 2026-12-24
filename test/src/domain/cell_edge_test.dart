import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

final _puzzle = Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: 3,
  rowCount: 2,
  cells: const [
    Cell(areaDefinitionId: 1, areaId: 1),
    Cell(areaDefinitionId: 1, areaId: 1),
    Cell(areaDefinitionId: 2, areaId: 2),
    Cell(areaDefinitionId: 1, areaId: 1),
    Cell.empty,
    Cell.empty,
  ],
  areaDefinitions: const [
    AreaDefinition(
      id: 1,
      name: 'Schlafzimmer',
      texture: AreaTexture('bretter_eiche'),
    ),
    AreaDefinition(id: 2, name: 'Flur', texture: AreaTexture('sand')),
  ],
  persons: const [],
  status: PuzzleStatus.unchecked,
);

void main() {
  group('CellEdge', () {
    group('when querying touching cells', () {
      test('given a horizontal inner edge, then it touches the cells north and '
          'south of it', () {
        const edge = CellEdge.horizontal(columnIndex: 1, nextRowIndex: 1);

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
        const edge = CellEdge.horizontal(columnIndex: 0, nextRowIndex: 0);

        expect(edge.touchingCells(_puzzle), [
          const CellPosition(column: 0, row: 0),
        ]);
      });

      test('given a horizontal southern outer edge, then it touches only the '
          'bottom cell', () {
        const edge = CellEdge.horizontal(columnIndex: 0, nextRowIndex: 2);

        expect(edge.touchingCells(_puzzle), [
          const CellPosition(column: 0, row: 1),
        ]);
      });

      test('given a vertical inner edge, then it touches the cells west and '
          'east of it', () {
        const edge = CellEdge.vertical(nextColumnIndex: 2, rowIndex: 0);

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
        const edge = CellEdge.vertical(nextColumnIndex: 0, rowIndex: 1);

        expect(edge.touchingCells(_puzzle), [
          const CellPosition(column: 0, row: 1),
        ]);
      });

      test('given a vertical eastern outer edge, then it touches only the '
          'rightmost cell', () {
        const edge = CellEdge.vertical(nextColumnIndex: 3, rowIndex: 0);

        expect(edge.touchingCells(_puzzle), [
          const CellPosition(column: 2, row: 0),
        ]);
      });
    });

    group('when checking area edge status', () {
      test('given an inner edge between two different areas, then it is a '
          'area edge', () {
        const edge = CellEdge.vertical(nextColumnIndex: 2, rowIndex: 0);

        expect(edge.isAreaEdgeOn(_puzzle), isTrue);
      });

      test(
        'given an inner edge inside the same area, then it is not an area edge',
        () {
          const verticalSameArea = CellEdge.vertical(
            nextColumnIndex: 1,
            rowIndex: 0,
          );
          const horizontalSameArea = CellEdge.horizontal(
            columnIndex: 0,
            nextRowIndex: 1,
          );

          expect(verticalSameArea.isAreaEdgeOn(_puzzle), isFalse);
          expect(horizontalSameArea.isAreaEdgeOn(_puzzle), isFalse);
        },
      );

      test(
        'given an outer edge bordering an area and the grid edge, then it is '
        'an area edge',
        () {
          const northOuter = CellEdge.horizontal(
            columnIndex: 0,
            nextRowIndex: 0,
          );
          const eastOuter = CellEdge.vertical(nextColumnIndex: 3, rowIndex: 0);

          expect(northOuter.isAreaEdgeOn(_puzzle), isTrue);
          expect(eastOuter.isAreaEdgeOn(_puzzle), isTrue);
        },
      );

      test('given an edge between an area and an empty cell, then it is a '
          'area edge', () {
        const horizontalEdge = CellEdge.horizontal(
          columnIndex: 1,
          nextRowIndex: 1,
        );
        const verticalEdge = CellEdge.vertical(nextColumnIndex: 1, rowIndex: 1);

        expect(horizontalEdge.isAreaEdgeOn(_puzzle), isTrue);
        expect(verticalEdge.isAreaEdgeOn(_puzzle), isTrue);
      });

      test('given an edge with no area on either side, then it is not a '
          'area edge', () {
        const betweenEmptyCells = CellEdge.vertical(
          nextColumnIndex: 2,
          rowIndex: 1,
        );
        const emptyToOutside = CellEdge.horizontal(
          columnIndex: 1,
          nextRowIndex: 2,
        );

        expect(betweenEmptyCells.isAreaEdgeOn(_puzzle), isFalse);
        expect(emptyToOutside.isAreaEdgeOn(_puzzle), isFalse);
      });

      test('given an out-of-bounds edge, then it is not an area edge', () {
        const outOfBoundsHorizontal = CellEdge.horizontal(
          columnIndex: 3,
          nextRowIndex: 0,
        );
        const outOfBoundsVertical = CellEdge.vertical(
          nextColumnIndex: 0,
          rowIndex: 2,
        );

        expect(outOfBoundsHorizontal.isAreaEdgeOn(_puzzle), isFalse);
        expect(outOfBoundsVertical.isAreaEdgeOn(_puzzle), isFalse);
      });
    });

    group('when querying axis alignment', () {
      test('given a horizontal edge, then it belongs only to its column', () {
        const edge = CellEdge.horizontal(columnIndex: 2, nextRowIndex: 1);

        expect(edge.alignedColumn, 2);
        expect(edge.alignedRow, isNull);
      });

      test('given a vertical edge, then it belongs only to its row', () {
        const edge = CellEdge.vertical(nextColumnIndex: 2, rowIndex: 1);

        expect(edge.alignedRow, 1);
        expect(edge.alignedColumn, isNull);
      });
    });

    group('when querying midpoint', () {
      test('given a horizontal edge, then its midpoint lies at the center of '
          'the column on the row boundary', () {
        const edge = CellEdge.horizontal(columnIndex: 2, nextRowIndex: 1);

        expect(edge.midpoint, (column: 2.5, row: 1.0));
      });

      test('given a vertical edge, then its midpoint lies on the column '
          'boundary at the center of the row', () {
        const edge = CellEdge.vertical(nextColumnIndex: 2, rowIndex: 1);

        expect(edge.midpoint, (column: 2.0, row: 1.5));
      });
    });

    group('when querying surrounding edges', () {
      test('given a cell position, then it returns its north, south, west, '
          'and east edges', () {
        expect(
          CellEdge.surrounding(const CellPosition(column: 2, row: 1)),
          unorderedEquals(const [
            CellEdge.horizontal(columnIndex: 2, nextRowIndex: 1),
            CellEdge.horizontal(columnIndex: 2, nextRowIndex: 2),
            CellEdge.vertical(nextColumnIndex: 2, rowIndex: 1),
            CellEdge.vertical(nextColumnIndex: 3, rowIndex: 1),
          ]),
        );
      });
    });

    test('given edges with the same orientation and coordinates, then they '
        'are equal and have the same hash code', () {
      const first = CellEdge.horizontal(columnIndex: 1, nextRowIndex: 2);
      const second = CellEdge.horizontal(columnIndex: 1, nextRowIndex: 2);
      const verticalSameCoords = CellEdge.vertical(
        nextColumnIndex: 1,
        rowIndex: 2,
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first, isNot(verticalSameCoords));
    });
  });
}
