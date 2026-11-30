import '../domain/index.dart';

import 'connected_object_sides.dart';
import 'pocket_corners_of.dart';

part 'continues_into_diagonal.dart';
part 'diagonal_of_corner.dart';

/// The corners of the object at [position] that show a corner pocket; a
/// corner shows a pocket iff both of its flanking sides connect into
/// neighbors and the diagonal cell between them does not hold the same
/// object type in the same area, so that walls (area borders), other
/// object types, empty cells and the map edge leave the corner open. A
/// purely diagonal neighbor never causes a pocket. [position] must be a
/// cell of [puzzle]'s map.
Set<CellCorner> connectedObjectCorners(Puzzle puzzle, CellPosition position) {
  final cell = puzzle.cellAt(position);
  if (cell.objectType == null) return const <CellCorner>{};
  final possibleCorners = pocketCornersOf(
    connectedObjectSides(puzzle, position),
  );
  return {
    for (final corner in possibleCorners)
      if (!_continuesIntoDiagonal(puzzle, position, corner, cell)) corner,
  };
}
