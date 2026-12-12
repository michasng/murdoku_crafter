import '../domain/index.dart';
import 'object_pictures_directory.dart';

/// The asset path of the window texture on a wall of [orientation].
String windowAssetPath(BorderEdgeOrientation orientation) =>
    '$objectPicturesDirectory/window_${orientation.name}'
    '$objectPictureFileExtension';
