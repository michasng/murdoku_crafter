part of 'connected_object_asset_path.dart';

String _maskOf(
  Set<CardinalDirection> connectedSides,
  Set<CellCorner> connectedCorners,
) => [
  for (final side in _maskBitOrder) connectedSides.contains(side) ? '1' : '0',
  for (final corner in CellCorner.values)
    connectedCorners.contains(corner) ? '1' : '0',
].join();
