import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/locate_border_edge.dart';

const _roomA = RoomDefinition(
  id: 1,
  name: 'Raum A',
  texture: RoomTexture('bretter_eiche'),
);
const _roomB = RoomDefinition(
  id: 2,
  name: 'Raum B',
  texture: RoomTexture('sand'),
);

final _puzzle = Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: 3,
  rowCount: 2,
  cells: const [
    Cell(roomDefinitionId: 1, roomId: 1),
    Cell(roomDefinitionId: 2, roomId: 2),
    Cell(roomDefinitionId: 2, roomId: 2),
    Cell(roomDefinitionId: 1, roomId: 1),
    Cell(roomDefinitionId: 2, roomId: 2),
    Cell.empty,
  ],
  roomDefinitions: const [_roomA, _roomB],
  characters: const [],
  status: PuzzleStatus.unchecked,
);

void main() {
  group('locateBorderEdge', () {
    BorderEdge? locate(Offset localPosition) =>
        locateBorderEdge(localPosition, puzzle: _puzzle, cellSizePixels: 100);

    test('given a point near an inner vertical wall, then that edge is '
        'found', () {
      expect(
        locate(const Offset(90, 50)),
        const BorderEdge.vertical(nextColumnIndex: 1, rowIndex: 0),
      );
    });

    test('given a point near a horizontal wall next to an empty cell, then '
        'that edge is found', () {
      expect(
        locate(const Offset(250, 90)),
        const BorderEdge.horizontal(columnIndex: 2, nextRowIndex: 1),
      );
    });

    test('given a point just outside an outer wall on any side, then that '
        'outer wall edge is found', () {
      expect(
        locate(const Offset(50, -15)),
        const BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 0),
      );
      expect(
        locate(const Offset(-15, 50)),
        const BorderEdge.vertical(nextColumnIndex: 0, rowIndex: 0),
      );
      expect(
        locate(const Offset(315, 50)),
        const BorderEdge.vertical(nextColumnIndex: 3, rowIndex: 0),
      );
      expect(
        locate(const Offset(50, 215)),
        const BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 2),
      );
    });

    test('given a point near a corner of two walls, then the closer wall is '
        'found', () {
      expect(
        locate(const Offset(10, 20)),
        const BorderEdge.vertical(nextColumnIndex: 0, rowIndex: 0),
      );
      expect(
        locate(const Offset(20, 10)),
        const BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 0),
      );
    });

    test('given a point at the center of a cell away from walls, then no edge '
        'is found', () {
      expect(locate(const Offset(50, 50)), isNull);
    });

    test('given a point on a shared edge between cells of the same room, then '
        'no edge is found', () {
      expect(locate(const Offset(50, 100)), isNull);
    });

    test('given a point on the outer edge of an empty cell, then no edge is '
        'found', () {
      expect(locate(const Offset(300, 150)), isNull);
      expect(locate(const Offset(250, 200)), isNull);
    });

    test('given a point far outside the map, then no edge is found', () {
      expect(locate(const Offset(50, -50)), isNull);
      expect(locate(const Offset(-50, 50)), isNull);
    });

    group('given only occupied border edges are targeted', () {
      const innerWindowEdge = BorderEdge.vertical(
        nextColumnIndex: 1,
        rowIndex: 0,
      );
      const outerWindowEdge = BorderEdge.horizontal(
        columnIndex: 0,
        nextRowIndex: 0,
      );
      final puzzleWithBorderObjects = _puzzle.copyWith(
        borderObjects: {
          innerWindowEdge: ObjectType.window,
          outerWindowEdge: ObjectType.window,
        },
      );

      BorderEdge? locateOccupied(Offset localPosition) => locateBorderEdge(
        localPosition,
        puzzle: puzzleWithBorderObjects,
        cellSizePixels: 100,
        onlyOccupied: true,
      );

      test('when hovering within the narrow hit zone of an inner or outer '
          'border object, then that edge is found', () {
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

      test('when hovering directly on a wall without a border object, then no '
          'edge is found', () {
        expect(locateOccupied(const Offset(0, 50)), isNull);
        expect(locateOccupied(const Offset(100, 150)), isNull);
      });
    });
  });
}
