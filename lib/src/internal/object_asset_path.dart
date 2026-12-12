import '../domain/index.dart';
import 'object_pictures_directory.dart';

/// The asset path of the default texture of [objectType].
String objectAssetPath(ObjectType objectType) =>
    '$objectPicturesDirectory/${objectType.defaultTextureName}'
    '$objectPictureFileExtension';
