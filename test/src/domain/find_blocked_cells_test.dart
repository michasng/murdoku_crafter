import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

const _room = Cell(roomDefinitionId: 0);

/// A 3 by 3 puzzle whose top-right cell is empty.
final _puzzle = Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: 3,
  rowCount: 3,
  cells: [_room, _room, Cell.empty, _room, _room, _room, _room, _room, _room],
  roomDefinitions: [
    const RoomDefinition(id: 0, name: 'Raum', texture: RoomTexture('sand')),
  ],
  characters: [],
  status: PuzzleStatus.unchecked,
);

void main() {
  group('findBlockedCells', () {
    test('given no placed cells, then no cell is blocked', () {
      expect(findBlockedCells(_puzzle, {}), isEmpty);
    });

    test('given a placed cell, then the other map cells of its row and column '
        'are blocked', () {
      final blockedCells = findBlockedCells(_puzzle, {
        const CellPosition(column: 2, row: 1),
      });

      expect(blockedCells, {
        const CellPosition(column: 0, row: 1),
        const CellPosition(column: 1, row: 1),
        const CellPosition(column: 2, row: 2),
      });
    });

    test('given two placed cells, then the lines of both are blocked', () {
      final blockedCells = findBlockedCells(_puzzle, {
        const CellPosition(column: 0, row: 0),
        const CellPosition(column: 1, row: 1),
      });

      expect(blockedCells, {
        const CellPosition(column: 1, row: 0),
        const CellPosition(column: 0, row: 1),
        const CellPosition(column: 2, row: 1),
        const CellPosition(column: 0, row: 2),
        const CellPosition(column: 1, row: 2),
      });
    });
  });
}
