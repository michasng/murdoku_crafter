part of 'connected_object_asset_paths.dart';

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
