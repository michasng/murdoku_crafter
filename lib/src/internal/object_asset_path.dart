import '../domain/index.dart';
import 'object_pictures_directory.dart';

/// The asset path of the texture of the single-cell [variant].
String objectAssetPath(ObjectVariant variant) =>
    '$objectPicturesDirectory/${variant.id}$objectPictureFileExtension';
