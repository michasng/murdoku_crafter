import '../connected_textures/index.dart';
import '../domain/index.dart';
import 'object_pictures_directory.dart';

/// The asset path of the picture of [objectType].
String objectAssetPath(ObjectType objectType) => objectType.hasConnectedTextures
    ? connectedObjectAssetPath(
        objectType,
        const <CardinalDirection>{},
        const <CellCorner>{},
      )
    : '$objectPicturesDirectory/${objectType.name}$objectPictureFileExtension';
