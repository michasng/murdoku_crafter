import '../domain/index.dart';
import 'connected_object_asset_path.dart';
import 'variant_combinations.dart';

/// The asset paths of all [connectedTextureVariantCount]
/// connected-texture variants of [objectType]: every combination of
/// connected sides, each with every combination of the corner pockets
/// possible for those sides.
List<String> connectedObjectAssetPaths(ObjectType objectType) => [
  for (final (:sides, :corners) in variantCombinations)
    connectedObjectAssetPath(objectType, sides, corners),
];
