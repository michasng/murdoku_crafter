import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/connected_textures/index.dart';
import 'package:murdoku_maker/src/domain/index.dart';

const _kitchen = AreaDefinition(
  id: 1,
  name: 'Küche',
  texture: AreaTexture.woodPlanks,
);
const _diningRoom = AreaDefinition(
  id: 2,
  name: 'Esszimmer',
  texture: AreaTexture.sand,
);

/// A puzzle drawn from [rows]: `1` is the kitchen floor, `2` the dining
/// room floor, `.` an empty cell, `T` a kitchen table, `t` a dining room
/// table and `C` a kitchen carpet.
Puzzle _puzzleFromRows(List<String> rows) => Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: rows.first.length,
  rowCount: rows.length,
  cells: [
    for (final row in rows)
      for (final symbol in row.split(''))
        switch (symbol) {
          '1' => Cell(areaDefinitionId: _kitchen.id),
          '2' => Cell(areaDefinitionId: _diningRoom.id),
          'T' => Cell(
            areaDefinitionId: _kitchen.id,
            objectType: ObjectType.table,
          ),
          't' => Cell(
            areaDefinitionId: _diningRoom.id,
            objectType: ObjectType.table,
          ),
          'C' => Cell(
            areaDefinitionId: _kitchen.id,
            objectType: ObjectType.carpet,
          ),
          _ => Cell.empty,
        },
  ],
  areaDefinitions: const [_kitchen, _diningRoom],
  characters: const [],
  status: PuzzleStatus.unchecked,
);

const _center = CellPosition(column: 1, row: 1);

/// A 3 by 3 puzzle holding a table at [_center] and further tables on the
/// neighboring cells of [connectedSides].
Puzzle _puzzleWithTablesOn(Set<CardinalDirection> connectedSides) =>
    _puzzleFromRows([
      '1${_neighbor(connectedSides, CardinalDirection.north)}1',
      '${_neighbor(connectedSides, CardinalDirection.west)}T'
          '${_neighbor(connectedSides, CardinalDirection.east)}',
      '1${_neighbor(connectedSides, CardinalDirection.south)}1',
    ]);

String _neighbor(
  Set<CardinalDirection> connectedSides,
  CardinalDirection side,
) => connectedSides.contains(side) ? 'T' : '1';

/// Every combination of the four cardinal directions.
List<Set<CardinalDirection>> get _allSideCombinations {
  var combinations = <Set<CardinalDirection>>[{}];
  for (final direction in CardinalDirection.values) {
    combinations = [
      for (final combination in combinations) ...[
        combination,
        {...combination, direction},
      ],
    ];
  }
  return combinations;
}

void main() {
  group('connectedObjectSides', () {
    test('given a table with tables on any combination of the four '
        'neighboring cells, then exactly those sides connect', () {
      for (final sides in _allSideCombinations) {
        final puzzle = _puzzleWithTablesOn(sides);

        expect(connectedObjectSides(puzzle, _center), sides);
      }
    });

    test('given a table next to a table of another area, then that side '
        'does not connect', () {
      final puzzle = _puzzleFromRows(['.t.', '1T1', '111']);

      expect(connectedObjectSides(puzzle, _center), isEmpty);
    });

    test('given a table next to another object type, then that side does '
        'not connect', () {
      final puzzle = _puzzleFromRows(['.C.', '1T1', '111']);

      expect(connectedObjectSides(puzzle, _center), isEmpty);
    });

    test('given a table next to an empty cell, then that side does not '
        'connect', () {
      final puzzle = _puzzleFromRows(['...', '1T1', '111']);

      expect(connectedObjectSides(puzzle, _center), isEmpty);
    });

    test('given a table at the map edge, then the sides off the map do '
        'not connect', () {
      final puzzle = _puzzleFromRows(['TT1', '111']);

      expect(
        connectedObjectSides(puzzle, const CellPosition(column: 0, row: 0)),
        {CardinalDirection.east},
      );
      expect(
        connectedObjectSides(puzzle, const CellPosition(column: 1, row: 0)),
        {CardinalDirection.west},
      );
    });

    test('given a cell without an object, then no side connects', () {
      final puzzle = _puzzleFromRows(['TT1', '111']);

      expect(
        connectedObjectSides(puzzle, const CellPosition(column: 2, row: 0)),
        isEmpty,
      );
    });
  });
}
