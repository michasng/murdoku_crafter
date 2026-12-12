import '../domain/index.dart';
import 'object_pictures_directory.dart';

const _verticalWindowTextureName = 'window_vertical';

/// The asset path of the window texture on a wall of [orientation].
String windowAssetPath(BorderEdgeOrientation orientation) {
  final textureName = switch (orientation) {
    .horizontal => ObjectType.window.defaultTextureName,
    .vertical => _verticalWindowTextureName,
  };
  return '$objectPicturesDirectory/$textureName$objectPictureFileExtension';
}
