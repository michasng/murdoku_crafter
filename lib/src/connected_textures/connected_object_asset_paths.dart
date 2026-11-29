import '../domain/index.dart';
import 'connected_object_asset_path.dart';

/// The asset paths of all sixteen connected-texture variants of
/// [objectType], one per combination of connected sides.
List<String> connectedObjectAssetPaths(ObjectType objectType) => [
  for (final connectedSides in _connectedSideCombinations)
    connectedObjectAssetPath(objectType, connectedSides),
];

/// Every combination of connected sides, in mask order.
const _connectedSideCombinations = <Set<CardinalDirection>>[
  {},
  {CardinalDirection.north},
  {CardinalDirection.east},
  {CardinalDirection.north, CardinalDirection.east},
  {CardinalDirection.south},
  {CardinalDirection.north, CardinalDirection.south},
  {CardinalDirection.east, CardinalDirection.south},
  {CardinalDirection.north, CardinalDirection.east, CardinalDirection.south},
  {CardinalDirection.west},
  {CardinalDirection.north, CardinalDirection.west},
  {CardinalDirection.east, CardinalDirection.west},
  {CardinalDirection.north, CardinalDirection.east, CardinalDirection.west},
  {CardinalDirection.south, CardinalDirection.west},
  {CardinalDirection.north, CardinalDirection.south, CardinalDirection.west},
  {CardinalDirection.east, CardinalDirection.south, CardinalDirection.west},
  {
    CardinalDirection.north,
    CardinalDirection.east,
    CardinalDirection.south,
    CardinalDirection.west,
  },
];
