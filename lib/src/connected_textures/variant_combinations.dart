import '../domain/index.dart';
import 'pocket_corners_of.dart';

/// The number of valid connected-texture variants per object type: every
/// combination of connected sides, each with every combination of the
/// corner pockets possible for those sides.
const connectedTextureVariantCount = 47;

/// One valid connected-texture variant: its connected sides and pocket
/// corners.
typedef VariantCombination = ({
  Set<CardinalDirection> sides,
  Set<CellCorner> corners,
});

/// Every valid connected-texture variant: every combination of connected
/// sides, each with every combination of the corner pockets possible for
/// those sides.
List<VariantCombination> get variantCombinations => [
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

/// Every subset of [corners], starting with the empty set, in corner bit
/// order.
List<Set<CellCorner>> _subsetsOfCorners(Set<CellCorner> corners) {
  var subsets = <Set<CellCorner>>[const <CellCorner>{}];
  for (final corner in CellCorner.values) {
    if (!corners.contains(corner)) continue;
    subsets = [
      for (final subset in subsets) ...[
        subset,
        {...subset, corner},
      ],
    ];
  }
  return subsets;
}
