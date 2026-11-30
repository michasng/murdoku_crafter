part of 'connected_object_asset_paths.dart';

/// One valid variant: its connected sides and pocket corners.
typedef _VariantCombination = ({
  Set<CardinalDirection> sides,
  Set<CellCorner> corners,
});

/// Every valid variant: every combination of connected sides, each with
/// every combination of the corner pockets possible for those sides.
List<_VariantCombination> get _variantCombinations => [
  for (final sides in _connectedSideCombinations)
    for (final corners in _subsetsOfCorners(pocketCornersOf(sides)))
      (sides: sides, corners: corners),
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
