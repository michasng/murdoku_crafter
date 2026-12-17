import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

const _bedroom = RoomDefinition(
  id: 1,
  name: 'Schlafzimmer',
  texture: RoomTexture('bretter_eiche'),
);
const _kitchen = RoomDefinition(
  id: 2,
  name: 'Küche',
  texture: RoomTexture('bretter_eiche'),
);

Puzzle _puzzleFromRows(List<String> rows) => Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: rows.first.length,
  rowCount: rows.length,
  cells: [
    for (final row in rows)
      for (final symbol in row.split(''))
        switch (symbol) {
          'B' => Cell(roomDefinitionId: _bedroom.id, roomId: _bedroom.id),
          'K' => Cell(roomDefinitionId: _kitchen.id, roomId: _kitchen.id),
          _ => Cell.empty,
        },
  ],
  roomDefinitions: const [_bedroom, _kitchen],
  characters: const [],
  status: PuzzleStatus.unchecked,
);

CellPosition _at(int column, int row) => CellPosition(column: column, row: row);

void main() {
  group('computeRooms', () {
    test('given stored room ids, then rooms keep them while labels follow '
        'reading order', () {
      final puzzle = Puzzle(
        id: 'id',
        name: 'Villa',
        columnCount: 3,
        rowCount: 1,
        cells: const [
          Cell(roomDefinitionId: 1, roomId: 7),
          Cell(roomDefinitionId: 2, roomId: 5),
          Cell(roomDefinitionId: 1, roomId: 3),
        ],
        roomDefinitions: const [_bedroom, _kitchen],
        characters: const [],
        status: PuzzleStatus.unchecked,
      );

      final rooms = computeRooms(puzzle);

      expect(
        {for (final room in rooms) room.id: room.label},
        {7: 'Schlafzimmer 1', 5: 'Küche', 3: 'Schlafzimmer 2'},
      );
    });

    test(
      'given one connected patch, then it forms one room without ordinal',
      () {
        final rooms = computeRooms(_puzzleFromRows(['BB.', 'B..']));

        expect(rooms, hasLength(1));
        expect(rooms.single.label, 'Schlafzimmer');
        expect(rooms.single.definition, _bedroom);
        expect(rooms.single.cells, {_at(0, 0), _at(1, 0), _at(0, 1)});
      },
    );

    test('given a definition forming several patches, then each gets an '
        'ordinal in reading order of its top-left-most cell', () {
      final rooms = computeRooms(_puzzleFromRows(['.KB', 'BK.', 'BKB']));

      expect(
        {for (final room in rooms) room.label: room.cells},
        {
          'Schlafzimmer 1': {_at(2, 0)},
          'Küche': {_at(1, 0), _at(1, 1), _at(1, 2)},
          'Schlafzimmer 2': {_at(0, 1), _at(0, 2)},
          'Schlafzimmer 3': {_at(2, 2)},
        },
      );
    });

    test('given diagonally touching cells, then they form separate rooms', () {
      final rooms = computeRooms(_puzzleFromRows(['B.', '.B']));

      expect(rooms.map((room) => room.label), [
        'Schlafzimmer 1',
        'Schlafzimmer 2',
      ]);
    });

    test('given an irregular room, then its label sits under the widest '
        'connected run of its lowest row', () {
      final rooms = computeRooms(_puzzleFromRows(['BBBBB', 'B.BB.']));

      expect(rooms.single.labelCells, [_at(2, 1), _at(3, 1)]);
    });

    test('given equally wide runs in the lowest row, then the label sits under '
        'the leftmost one', () {
      final rooms = computeRooms(_puzzleFromRows(['BBB', 'B.B']));

      expect(rooms.single.labelCells, [_at(0, 1)]);
    });
  });
}
