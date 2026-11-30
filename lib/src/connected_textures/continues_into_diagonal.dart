part of 'connected_object_corners.dart';

bool _continuesIntoDiagonal(
  Puzzle puzzle,
  CellPosition position,
  CellCorner corner,
  Cell cell,
) {
  final diagonal = _diagonalOf(position, corner);
  if (diagonal.column < 0 ||
      diagonal.column >= puzzle.columnCount ||
      diagonal.row < 0 ||
      diagonal.row >= puzzle.rowCount) {
    return false;
  }
  final diagonalCell = puzzle.cellAt(diagonal);
  return diagonalCell.objectType == cell.objectType &&
      diagonalCell.areaDefinitionId == cell.areaDefinitionId;
}
