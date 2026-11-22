import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/internal/collect_area_border_edges.dart';

const _hall = AreaDefinition(id: 1, name: 'Flur', texture: AreaTexture.sand);
const _kitchen = AreaDefinition(
  id: 2,
  name: 'Küche',
  texture: AreaTexture.sand,
);

/// A puzzle of a single row of cells with the given area definition IDs.
Puzzle _rowPuzzle(List<int?> areaDefinitionIds) => Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: areaDefinitionIds.length,
  rowCount: 1,
  cells: [for (final id in areaDefinitionIds) Cell(areaDefinitionId: id)],
  areaDefinitions: const [_hall, _kitchen],
  characters: const [],
  status: PuzzleStatus.unchecked,
);

void main() {
  group('collectAreaBorderEdges', () {
    test('given one area, then only the map edge is a border', () {
      final puzzle = _rowPuzzle([1, 1]);

      final edges = collectAreaBorderEdges(puzzle, computeAreas(puzzle));

      expect(edges, {
        (const Offset(0, 0), const Offset(1, 0)),
        (const Offset(1, 0), const Offset(2, 0)),
        (const Offset(0, 1), const Offset(1, 1)),
        (const Offset(1, 1), const Offset(2, 1)),
        (const Offset(0, 0), const Offset(0, 1)),
        (const Offset(2, 0), const Offset(2, 1)),
      });
    });

    test('given two areas with the same texture, then a border separates '
        'them', () {
      final puzzle = _rowPuzzle([1, 2]);

      final edges = collectAreaBorderEdges(puzzle, computeAreas(puzzle));

      expect(edges, contains((const Offset(1, 0), const Offset(1, 1))));
    });

    test('given an empty cell, then the map edge runs around it', () {
      final puzzle = _rowPuzzle([1, null]);

      final edges = collectAreaBorderEdges(puzzle, computeAreas(puzzle));

      expect(edges, contains((const Offset(1, 0), const Offset(1, 1))));
      expect(edges, isNot(contains((const Offset(1, 0), const Offset(2, 0)))));
    });
  });
}
