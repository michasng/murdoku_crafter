import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/collect_room_border_edges.dart';

const _hall = RoomDefinition(id: 1, name: 'Flur', texture: RoomTexture('sand'));
const _kitchen = RoomDefinition(
  id: 2,
  name: 'Küche',
  texture: RoomTexture('sand'),
);

/// A puzzle of a single row of cells with the given room definition IDs.
Puzzle _rowPuzzle(List<int?> roomDefinitionIds) => Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: roomDefinitionIds.length,
  rowCount: 1,
  cells: [for (final id in roomDefinitionIds) Cell(roomDefinitionId: id)],
  roomDefinitions: const [_hall, _kitchen],
  characters: const [],
  status: PuzzleStatus.unchecked,
);

void main() {
  group('collectRoomBorderEdges', () {
    test('given one room, then only the map edge is a border', () {
      final puzzle = _rowPuzzle([1, 1]);

      final edges = collectRoomBorderEdges(puzzle, computeRooms(puzzle));

      expect(edges, {
        (const Offset(0, 0), const Offset(1, 0)),
        (const Offset(1, 0), const Offset(2, 0)),
        (const Offset(0, 1), const Offset(1, 1)),
        (const Offset(1, 1), const Offset(2, 1)),
        (const Offset(0, 0), const Offset(0, 1)),
        (const Offset(2, 0), const Offset(2, 1)),
      });
    });

    test('given two rooms with the same texture, then a border separates '
        'them', () {
      final puzzle = _rowPuzzle([1, 2]);

      final edges = collectRoomBorderEdges(puzzle, computeRooms(puzzle));

      expect(edges, contains((const Offset(1, 0), const Offset(1, 1))));
    });

    test('given an empty cell, then the map edge runs around it', () {
      final puzzle = _rowPuzzle([1, null]);

      final edges = collectRoomBorderEdges(puzzle, computeRooms(puzzle));

      expect(edges, contains((const Offset(1, 0), const Offset(1, 1))));
      expect(edges, isNot(contains((const Offset(1, 0), const Offset(2, 0)))));
    });
  });
}
