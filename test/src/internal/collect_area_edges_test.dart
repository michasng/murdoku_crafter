import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/collect_area_edges.dart';

Puzzle _rowPuzzle(List<int?> areaDefinitionIds) => Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: areaDefinitionIds.length,
  rowCount: 1,
  cells: [
    for (final id in areaDefinitionIds) Cell(areaDefinitionId: id, areaId: id),
  ],
  areaDefinitions: const [
    AreaDefinition(id: 1, name: 'Flur', texture: AreaTexture('sand')),
    AreaDefinition(id: 2, name: 'Küche', texture: AreaTexture('sand')),
  ],
  persons: const [],
  status: PuzzleStatus.unchecked,
);

void main() {
  group('collectAreaEdges', () {
    test('given one area, then only the grid edge is an area edge', () {
      final puzzle = _rowPuzzle([1, 1]);

      final edges = collectAreaEdges(puzzle, computeAreas(puzzle));

      expect(edges, {
        (const Offset(0, 0), const Offset(1, 0)),
        (const Offset(1, 0), const Offset(2, 0)),
        (const Offset(0, 1), const Offset(1, 1)),
        (const Offset(1, 1), const Offset(2, 1)),
        (const Offset(0, 0), const Offset(0, 1)),
        (const Offset(2, 0), const Offset(2, 1)),
      });
    });

    test('given two areas with the same texture, then an area edge separates '
        'them', () {
      final puzzle = _rowPuzzle([1, 2]);

      final edges = collectAreaEdges(puzzle, computeAreas(puzzle));

      expect(edges, contains((const Offset(1, 0), const Offset(1, 1))));
    });

    test('given an empty cell, then the grid edge runs around it', () {
      final puzzle = _rowPuzzle([1, null]);

      final edges = collectAreaEdges(puzzle, computeAreas(puzzle));

      expect(edges, contains((const Offset(1, 0), const Offset(1, 1))));
      expect(edges, isNot(contains((const Offset(1, 0), const Offset(2, 0)))));
    });
  });
}
