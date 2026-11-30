import '../domain/index.dart';
import 'connected_object_asset_path.dart';
import 'pocket_corners_of.dart';

part 'subsets_of_corners.dart';
part 'variant_combinations.dart';

/// The asset paths of all forty-seven connected-texture variants of
/// [objectType]: every combination of connected sides, each with every
/// combination of the corner pockets possible for those sides.
List<String> connectedObjectAssetPaths(ObjectType objectType) => [
  for (final (:sides, :corners) in _variantCombinations)
    connectedObjectAssetPath(objectType, sides, corners),
];
