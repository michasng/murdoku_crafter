import '../domain/index.dart';
import 'object_pictures_directory.dart';

const _verticalWindowTextureName = 'window_vertical';

String windowAssetPath(BorderEdgeOrientation orientation) {
  final textureName = switch (orientation) {
    .horizontal => ObjectType.window.defaultTextureName,
    .vertical => _verticalWindowTextureName,
  };
  return '$objectPicturesDirectory/$textureName$objectPictureFileExtension';
}
