import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

const _bedroom = AreaDefinition(
  id: 1,
  name: 'Schlafzimmer',
  texture: AreaTexture('bretter_eiche'),
);
const _kitchen = AreaDefinition(
  id: 2,
  name: 'Küche',
  texture: AreaTexture('bretter_eiche'),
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
          'B' => Cell(areaDefinitionId: _bedroom.id, areaId: _bedroom.id),
          'K' => Cell(areaDefinitionId: _kitchen.id, areaId: _kitchen.id),
          _ => Cell.empty,
        },
  ],
  areaDefinitions: const [_bedroom, _kitchen],
  persons: const [],
  status: PuzzleStatus.unchecked,
);

CellPosition _at(int column, int row) => CellPosition(column: column, row: row);

void main() {
  group('computeAreas', () {
    test('given stored area ids, then areas keep them while labels follow '
        'reading order', () {
      final puzzle = Puzzle(
        id: 'id',
        name: 'Villa',
        columnCount: 3,
        rowCount: 1,
        cells: const [
          Cell(areaDefinitionId: 1, areaId: 7),
          Cell(areaDefinitionId: 2, areaId: 5),
          Cell(areaDefinitionId: 1, areaId: 3),
        ],
        areaDefinitions: const [_bedroom, _kitchen],
        persons: const [],
        status: PuzzleStatus.unchecked,
      );

      final areas = computeAreas(puzzle);

      expect(
        {for (final area in areas) area.id: area.label},
        {7: 'Schlafzimmer 1', 5: 'Küche', 3: 'Schlafzimmer 2'},
      );
    });

    test(
      'given one connected patch, then it forms one area without ordinal',
      () {
        final areas = computeAreas(_puzzleFromRows(['BB.', 'B..']));

        expect(areas, hasLength(1));
        expect(areas.single.label, 'Schlafzimmer');
        expect(areas.single.definition, _bedroom);
        expect(areas.single.cells, {_at(0, 0), _at(1, 0), _at(0, 1)});
      },
    );

    test('given a definition forming several patches, then each gets an '
        'ordinal in reading order of its top-left-most cell', () {
      final areas = computeAreas(_puzzleFromRows(['.KB', 'BK.', 'BKB']));

      expect(
        {for (final area in areas) area.label: area.cells},
        {
          'Schlafzimmer 1': {_at(2, 0)},
          'Küche': {_at(1, 0), _at(1, 1), _at(1, 2)},
          'Schlafzimmer 2': {_at(0, 1), _at(0, 2)},
          'Schlafzimmer 3': {_at(2, 2)},
        },
      );
    });

    test('given diagonally touching cells, then they form separate areas', () {
      final areas = computeAreas(_puzzleFromRows(['B.', '.B']));

      expect(areas.map((area) => area.label), [
        'Schlafzimmer 1',
        'Schlafzimmer 2',
      ]);
    });

    test('given an irregular area, then its label sits under the widest '
        'connected run of its lowest row', () {
      final areas = computeAreas(_puzzleFromRows(['BBBBB', 'B.BB.']));

      expect(areas.single.labelCells, [_at(2, 1), _at(3, 1)]);
    });

    test('given equally wide runs in the lowest row, then the label sits under '
        'the leftmost one', () {
      final areas = computeAreas(_puzzleFromRows(['BBB', 'B.B']));

      expect(areas.single.labelCells, [_at(0, 1)]);
    });
  });
}
