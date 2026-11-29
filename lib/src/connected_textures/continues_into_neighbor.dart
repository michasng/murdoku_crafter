part of 'connected_object_sides.dart';

bool _continuesIntoNeighbor(
  Puzzle puzzle,
  CellPosition position,
  CardinalDirection side,
  Cell cell,
) {
  final neighbor = _neighborOf(position, side);
  if (neighbor.column < 0 ||
      neighbor.column >= puzzle.columnCount ||
      neighbor.row < 0 ||
      neighbor.row >= puzzle.rowCount) {
    return false;
  }
  final neighborCell = puzzle.cellAt(neighbor);
  return neighborCell.objectType == cell.objectType &&
      neighborCell.areaDefinitionId == cell.areaDefinitionId;
}
