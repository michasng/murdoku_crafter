import '../domain/index.dart';
import 'object_part_asset_path.dart';

/// Every bundled asset path for the parts of multi-cell [objectType].
Iterable<String> multiCellObjectAssetPaths(ObjectType objectType) => [
  for (final orientation in CardinalDirection.values)
    for (
      var partIndex = 0;
      partIndex < objectType.footprint.length;
      partIndex++
    )
      objectPartAssetPath(objectType, orientation, partIndex),
];
