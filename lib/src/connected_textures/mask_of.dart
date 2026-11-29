part of 'connected_object_asset_path.dart';

String _maskOf(Set<CardinalDirection> connectedSides) => [
  for (final side in _maskBitOrder) connectedSides.contains(side) ? '1' : '0',
].join();
