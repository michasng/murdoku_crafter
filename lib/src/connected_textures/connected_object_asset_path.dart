import '../domain/index.dart';

/// The asset path of the connected-texture variant of [objectType] for the
/// given [connectedSides], named by a four-bit mask in north, east, south,
/// west bit order; e.g. `1011` names the north, south and west variant.
String connectedObjectAssetPath(
  ObjectType objectType,
  Set<CardinalDirection> connectedSides,
) => 'assets/objects/${objectType.name}/${_maskOf(connectedSides)}.svg';

String _maskOf(Set<CardinalDirection> connectedSides) => [
  for (final side in _maskBitOrder) connectedSides.contains(side) ? '1' : '0',
].join();

/// The sides in the bit order of the variant mask, which differs from
/// [CardinalDirection]'s declaration order.
const _maskBitOrder = [
  CardinalDirection.north,
  CardinalDirection.east,
  CardinalDirection.south,
  CardinalDirection.west,
];
