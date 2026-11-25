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

    group('given a corner check', () {
      test('walls on two perpendicular sides make a corner', () {
        final facts = MapFacts(_puzzleFromRows(['BB', 'BB']));

        expect(facts.isCorner(_at(0, 0)), isTrue);
      });

      test('walls on three sides make a corner', () {
        final facts = MapFacts(_puzzleFromRows(['BB']));

        expect(facts.isCorner(_at(0, 0)), isTrue);
      });

      test('walls on two opposite sides do not make a corner', () {
        final facts = MapFacts(_puzzleFromRows(['B', 'B', 'B']));

        expect(facts.isCorner(_at(0, 1)), isFalse);
      });

      test('a wall on a single side does not make a corner', () {
        final facts = MapFacts(_puzzleFromRows(['BBB', 'BBB']));

        expect(facts.isCorner(_at(1, 0)), isFalse);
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
