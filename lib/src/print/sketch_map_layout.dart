import 'dart:ui';

import '../domain/index.dart';
import '../internal/collect_room_border_edges.dart';

class SketchMapLayout {
  const SketchMapLayout({
    required this.roomCells,
    required this.nonOccupiableCells,
    required this.roomBorderEdges,
    required this.occupiableObjectBounds,
    required this.borderObjectEdges,
  });

  factory SketchMapLayout.fromPuzzle(Puzzle puzzle) {
    final rooms = computeRooms(puzzle);
    return SketchMapLayout(
      roomCells: [for (final room in rooms) ...room.cells],
      nonOccupiableCells: [
        for (final position in puzzle.positions)
          if (_isNonOccupiable(puzzle.cellAt(position).objectType)) position,
      ],
      roomBorderEdges: collectRoomBorderEdges(puzzle, rooms),
      occupiableObjectBounds: _collectOccupiableObjectBounds(puzzle),
      borderObjectEdges: [
        for (final MapEntry(key: edge, value: objectType)
            in puzzle.borderObjects.entries)
          if (objectType.isBorderObject) edge,
      ],
    );
  }

  final List<CellPosition> roomCells;

  final List<CellPosition> nonOccupiableCells;

  final Set<(Offset, Offset)> roomBorderEdges;

  final List<Rect> occupiableObjectBounds;

  final List<BorderEdge> borderObjectEdges;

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
