import '../domain/index.dart';
import 'object_pictures_directory.dart';

/// The bundled SVG asset path and horizontal mirroring flag for part
/// [partIndex] of multi-cell [objectType] facing [orientation].
({String assetPath, bool isMirroredHorizontally}) resolveObjectPartAsset(
  ObjectType objectType,
  CardinalDirection orientation,
  int partIndex,
) {
  final isMirroredHorizontally = orientation == CardinalDirection.west;
  final assetOrientation = isMirroredHorizontally
      ? CardinalDirection.east
      : orientation;
  return (
    assetPath:
        '$objectPicturesDirectory/${objectType.name}/'
        '${assetOrientation.name}_$partIndex$objectPictureFileExtension',
    isMirroredHorizontally: isMirroredHorizontally,
  );
}
