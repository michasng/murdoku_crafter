import '../domain/index.dart';
import 'object_part_asset_path.dart';

Iterable<String> multiCellObjectAssetPaths(
  ObjectType objectType,
  ObjectVariant variant,
) => [
  for (final orientation
      in objectType.isRotatable
          ? CardinalDirection.values
          : const [ObjectType.defaultOrientation])
    for (var partIndex = 0; partIndex < variant.footprint.length; partIndex++)
      objectPartAssetPath(objectType, variant, orientation, partIndex),
];
