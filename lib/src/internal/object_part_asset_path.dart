import '../domain/index.dart';
import 'object_pictures_directory.dart';

// Rotatable objects have a texture per orientation, so none is rotated or
// mirrored; other objects have one texture per part.
String objectPartAssetPath(
  ObjectType objectType,
  ObjectVariant variant,
  CardinalDirection orientation,
  int partIndex,
) {
  const bedPartNames = ['head', 'foot'];
  final textureName = objectType.isRotatable
      ? 'red_bed_${bedPartNames[partIndex]}_${orientation.name}'
      : variant.partTextureNames[partIndex];
  return '$objectPicturesDirectory/$textureName$objectPictureFileExtension';
}
