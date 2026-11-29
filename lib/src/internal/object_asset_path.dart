import '../connected_textures/index.dart';
import '../domain/index.dart';
import 'object_pictures_directory.dart';

/// The asset path of the picture of [objectType].
String objectAssetPath(ObjectType objectType) => objectType.hasConnectedTextures
    ? connectedObjectAssetPath(objectType, const <CardinalDirection>{})
    : '$objectPicturesDirectory/${objectType.name}$objectPictureFileExtension';
