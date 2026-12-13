import '../domain/index.dart';
import 'object_pictures_directory.dart';

String objectAssetPath(ObjectVariant variant) =>
    '$objectPicturesDirectory/${variant.id}$objectPictureFileExtension';
