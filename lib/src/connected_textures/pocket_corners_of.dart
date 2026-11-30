import '../domain/index.dart';

part 'flanks_of_corner.dart';

/// The corners that can hold a pocket for [connectedSides]: a corner can
/// hold a pocket only when both of its flanking sides connect.
Set<CellCorner> pocketCornersOf(Set<CardinalDirection> connectedSides) => {
  for (final corner in CellCorner.values)
    if (_flanksOfCorner(corner).every(connectedSides.contains)) corner,
};
