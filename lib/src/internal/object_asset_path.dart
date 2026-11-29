import '../connected_textures/index.dart';
import '../domain/index.dart';

/// The asset path of the picture of [objectType].
String objectAssetPath(ObjectType objectType) => objectType.hasConnectedTextures
    ? connectedObjectAssetPath(objectType, const <CardinalDirection>{})
    : 'assets/objects/${objectType.name}.svg';
