import 'dart:ui';

import '../domain/index.dart';
import '../internal/collect_area_edges.dart';

class SketchGridLayout {
  const SketchGridLayout({
    required this.areaCells,
    required this.nonOccupiableCells,
    required this.areaEdges,
    required this.occupiableObjectBounds,
    required this.edgeObjectEdges,
  });

  factory SketchGridLayout.fromPuzzle(Puzzle puzzle) {
    final areas = computeAreas(puzzle);
    return SketchGridLayout(
      areaCells: [for (final area in areas) ...area.cells],
      nonOccupiableCells: [
        for (final position in puzzle.positions)
          if (_isNonOccupiable(puzzle.cellAt(position).objectType)) position,
      ],
      areaEdges: collectAreaEdges(puzzle, areas),
      occupiableObjectBounds: _collectOccupiableObjectBounds(puzzle),
      edgeObjectEdges: [
        for (final MapEntry(key: edge, value: objectType)
            in puzzle.edgeObjects.entries)
          if (objectType.isEdgeObject) edge,
      ],
    );
  }

  final List<CellPosition> areaCells;

  final List<CellPosition> nonOccupiableCells;

  final Set<(Offset, Offset)> areaEdges;

  final List<Rect> occupiableObjectBounds;

  final List<CellEdge> edgeObjectEdges;

  static bool _isNonOccupiable(ObjectType? objectType) =>
      objectType != null && !objectType.isOccupiable;

  static List<Rect> _collectOccupiableObjectBounds(Puzzle puzzle) {
    final bounds = <Rect>[];
    final visited = <CellPosition>{};
    for (final position in puzzle.positions) {
      if (visited.contains(position)) continue;
      if (puzzle.cellAt(position).objectType?.isOccupiable != true) continue;
      final footprint = objectInstancePositions(puzzle, position);
      visited.addAll(footprint);
      bounds.add(
        footprint
            .map(_boundsOfCell)
            .reduce((combined, rect) => combined.expandToInclude(rect)),
      );
    }
    return bounds;
  }

  static Rect _boundsOfCell(CellPosition cell) =>
      Rect.fromLTWH(cell.column.toDouble(), cell.row.toDouble(), 1, 1);
}
