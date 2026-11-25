import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';

const _bedroom = AreaDefinition(
  id: 1,
  name: 'Schlafzimmer',
  texture: AreaTexture.woodPlanks,
);
const _kitchen = AreaDefinition(
  id: 2,
  name: 'Küche',
  texture: AreaTexture.woodPlanks,
);

/// A puzzle drawn from [rows]: `B` is the bedroom, `K` the kitchen and `.` an
/// empty cell.
Puzzle _puzzleFromRows(List<String> rows) => Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: rows.first.length,
  rowCount: rows.length,
  cells: [
    for (final row in rows)
      for (final symbol in row.split(''))
        switch (symbol) {
          'B' => Cell(areaDefinitionId: _bedroom.id),
          'K' => Cell(areaDefinitionId: _kitchen.id),
          _ => Cell.empty,
        },
  ],
  areaDefinitions: const [_bedroom, _kitchen],
  characters: const [],
  status: PuzzleStatus.unchecked,
);

CellPosition _at(int column, int row) => CellPosition(column: column, row: row);

void main() {
  group('MapFacts', () {
    group('given a single room', () {
      final facts = MapFacts(_puzzleFromRows(['BB', 'BB']));

      test('a corner cell has walls only on the map edge', () {
        expect(facts.wallSidesAt(_at(0, 0)), {
          CardinalDirection.north,
          CardinalDirection.west,
        });
      });

      test('a cell with a neighbor on every side has no walls', () {
        final inner = MapFacts(_puzzleFromRows(['BBB', 'BBB', 'BBB']));

        expect(inner.wallSidesAt(_at(1, 1)), isEmpty);
      });
    });

    group('given two rooms side by side', () {
      final facts = MapFacts(_puzzleFromRows(['BK']));

      test('the side facing the other room is a wall', () {
        expect(facts.wallSidesAt(_at(0, 0)), contains(CardinalDirection.east));
        expect(facts.wallSidesAt(_at(1, 0)), contains(CardinalDirection.west));
      });
    });

    group('given an irregular map', () {
      final facts = MapFacts(_puzzleFromRows(['BB.', 'BKB', '.BB']));

      test('a side facing an empty cell is a wall', () {
        expect(facts.wallSidesAt(_at(1, 0)), {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
        });
      });

      test('a lone room cell inside another room is walled on every side', () {
        expect(facts.wallSidesAt(_at(1, 1)), CardinalDirection.values.toSet());
      });

      test('a cell of the same room keeps open sides toward its room', () {
        expect(facts.wallSidesAt(_at(0, 1)), {
          CardinalDirection.west,
          CardinalDirection.east,
          CardinalDirection.south,
        });
      });
    });
  });
}
