import '../connected_textures/index.dart';
import '../domain/index.dart';
import 'object_pictures_directory.dart';
import 'resolve_object_part_asset.dart';

/// The asset path of the picture of [objectType].
String objectAssetPath(ObjectType objectType) {
  if (objectType.isMultiCell) {
    return resolveObjectPartAsset(
      objectType,
      ObjectType.defaultOrientation,
      0,
    ).assetPath;
  }
  return objectType.hasConnectedTextures
      ? connectedObjectAssetPath(
          objectType,
          const <CardinalDirection>{},
          const <CellCorner>{},
        )
      : '$objectPicturesDirectory/${objectType.name}$objectPictureFileExtension';
}
