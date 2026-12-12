import '../domain/index.dart';
import 'object_pictures_directory.dart';

const _bedPartNames = ['head', 'foot'];

/// The asset path of the texture of part [partIndex] of multi-cell
/// [objectType] facing [orientation].
///
/// Every orientation has its own texture, so none is rotated or mirrored.
String objectPartAssetPath(
  ObjectType objectType,
  CardinalDirection orientation,
  int partIndex,
) =>
    '$objectPicturesDirectory/red_bed_${_bedPartNames[partIndex]}_'
    '${orientation.name}$objectPictureFileExtension';
