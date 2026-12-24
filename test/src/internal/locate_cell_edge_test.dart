import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/locate_cell_edge.dart';

final _puzzle = Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: 3,
  rowCount: 2,
  cells: const [
    Cell(areaDefinitionId: 1, areaId: 1),
    Cell(areaDefinitionId: 2, areaId: 2),
    Cell(areaDefinitionId: 2, areaId: 2),
    Cell(areaDefinitionId: 1, areaId: 1),
    Cell(areaDefinitionId: 2, areaId: 2),
    Cell.empty,
  ],
  areaDefinitions: const [
    AreaDefinition(
      id: 1,
      name: 'Bereich A',
      texture: AreaTexture('bretter_eiche'),
    ),
    AreaDefinition(id: 2, name: 'Bereich B', texture: AreaTexture('sand')),
  ],
  persons: const [],
  status: PuzzleStatus.unchecked,
);

void main() {
  group('locateCellEdge', () {
    CellEdge? locate(Offset localPosition) =>
        locateCellEdge(localPosition, puzzle: _puzzle, cellSizePixels: 100);

    test('given a point near an inner vertical area edge, then that edge is '
        'found', () {
      expect(
        locate(const Offset(90, 50)),
        const CellEdge.vertical(nextColumnIndex: 1, rowIndex: 0),
      );
    });

    test(
      'given a point near a horizontal area edge next to an empty cell, then '
      'that edge is found',
      () {
        expect(
          locate(const Offset(250, 90)),
          const CellEdge.horizontal(columnIndex: 2, nextRowIndex: 1),
        );
      },
    );

    test('given a point just outside an outer area edge on any side, then that '
        'outer area edge is found', () {
      expect(
        locate(const Offset(50, -15)),
        const CellEdge.horizontal(columnIndex: 0, nextRowIndex: 0),
      );
      expect(
        locate(const Offset(-15, 50)),
        const CellEdge.vertical(nextColumnIndex: 0, rowIndex: 0),
      );
      expect(
        locate(const Offset(315, 50)),
        const CellEdge.vertical(nextColumnIndex: 3, rowIndex: 0),
      );
      expect(
        locate(const Offset(50, 215)),
        const CellEdge.horizontal(columnIndex: 0, nextRowIndex: 2),
      );
    });

    test('given a point near a corner of two area edges, then the closer area edge is '
        'found', () {
      expect(
        locate(const Offset(10, 20)),
        const CellEdge.vertical(nextColumnIndex: 0, rowIndex: 0),
      );
      expect(
        locate(const Offset(20, 10)),
        const CellEdge.horizontal(columnIndex: 0, nextRowIndex: 0),
      );
    });

    test('given a point at the center of a cell away from area edges, then no edge '
        'is found', () {
      expect(locate(const Offset(50, 50)), isNull);
    });

    test('given a point on a shared edge between cells of the same area, then '
        'no edge is found', () {
      expect(locate(const Offset(50, 100)), isNull);
    });

    test('given a point on the outer edge of an empty cell, then no edge is '
        'found', () {
      expect(locate(const Offset(300, 150)), isNull);
      expect(locate(const Offset(250, 200)), isNull);
    });

    test('given a point far outside the grid, then no edge is found', () {
      expect(locate(const Offset(50, -50)), isNull);
      expect(locate(const Offset(-50, 50)), isNull);
    });

    group('given only occupied cell edges are targeted', () {
      const innerWindowEdge = CellEdge.vertical(
        nextColumnIndex: 1,
        rowIndex: 0,
      );
      const outerWindowEdge = CellEdge.horizontal(
        columnIndex: 0,
        nextRowIndex: 0,
      );
      final puzzleWithEdgeObjects = _puzzle.copyWith(
        edgeObjects: {
          innerWindowEdge: ObjectType.window,
          outerWindowEdge: ObjectType.window,
        },
      );

      CellEdge? locateOccupied(Offset localPosition) => locateCellEdge(
        localPosition,
        puzzle: puzzleWithEdgeObjects,
        cellSizePixels: 100,
        restrictedToOccupied: true,
      );

      test('when hovering within the narrow hit zone of an inner or outer '
          'edge object, then that edge is found', () {
        expect(locateOccupied(const Offset(90, 50)), innerWindowEdge);
        expect(locateOccupied(const Offset(110, 50)), innerWindowEdge);
        expect(locateOccupied(const Offset(50, 10)), outerWindowEdge);
        expect(locateOccupied(const Offset(50, -10)), outerWindowEdge);
      });

      test('when hovering outside the narrow hit zone in the cell interior, '
          'then no edge is found', () {
        expect(locateOccupied(const Offset(75, 50)), isNull);
        expect(locateOccupied(const Offset(50, 25)), isNull);
        expect(locateOccupied(const Offset(50, -25)), isNull);
      });

      test('when hovering directly on an area edge without an edge object, then no '
          'edge is found', () {
        expect(locateOccupied(const Offset(0, 50)), isNull);
        expect(locateOccupied(const Offset(100, 150)), isNull);
      });
    });
  });
}
