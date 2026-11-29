import '../domain/index.dart';

part 'continues_into_neighbor.dart';
part 'neighbor_of.dart';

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
