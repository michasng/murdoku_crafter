import '../domain/index.dart';
import 'resolve_object_part_asset.dart';

const _bundledPartOrientations = [
  CardinalDirection.north,
  CardinalDirection.south,
  CardinalDirection.east,
];

/// Every bundled SVG asset path for the parts of multi-cell [objectType].
Iterable<String> multiCellObjectAssetPaths(ObjectType objectType) => [
  for (final orientation in _bundledPartOrientations)
    for (
      var partIndex = 0;
      partIndex < objectType.footprint.length;
      partIndex++
    )
      resolveObjectPartAsset(objectType, orientation, partIndex).assetPath,
];
