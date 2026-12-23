import '../domain/index.dart';
import 'object_pictures_directory.dart';

String windowAssetPath(BorderEdgeOrientation orientation) {
  final textureName = switch (orientation) {
    .horizontal => ObjectType.window.defaultTextureName,
    .vertical => 'window_vertical',
  };
  return '$objectPicturesDirectory/$textureName$objectPictureFileExtension';
}
