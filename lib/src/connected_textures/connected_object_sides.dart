import '../domain/index.dart';

/// The sides on which the object at [position] continues into a
/// neighboring cell of [puzzle]'s map; [position] must be a cell of the
/// map. A side connects iff the neighboring cell exists, holds the same
/// object type and belongs to the same area, so that walls (area
/// borders), other object types, empty cells and the map edge leave the
/// side open.
Set<CardinalDirection> connectedObjectSides(
  Puzzle puzzle,
  CellPosition position,
) {
  final cell = puzzle.cellAt(position);
  if (cell.objectType == null) return const <CardinalDirection>{};
  return {
    for (final side in CardinalDirection.values)
      if (_continuesIntoNeighbor(puzzle, position, side, cell)) side,
  };
}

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

CellPosition _neighborOf(CellPosition position, CardinalDirection side) =>
    switch (side) {
      CardinalDirection.north => CellPosition(
        column: position.column,
        row: position.row - 1,
      ),
      CardinalDirection.east => CellPosition(
        column: position.column + 1,
        row: position.row,
      ),
      CardinalDirection.south => CellPosition(
        column: position.column,
        row: position.row + 1,
      ),
      CardinalDirection.west => CellPosition(
        column: position.column - 1,
        row: position.row,
      ),
    };
