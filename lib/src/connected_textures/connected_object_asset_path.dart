import '../domain/index.dart';
import '../internal/object_pictures_directory.dart';

part 'mask_bit_order.dart';
part 'mask_of.dart';

/// The asset path of the connected-texture variant of [objectType] for the
/// given [connectedSides], named by a four-bit mask in north, east, south,
/// west bit order; e.g. `1011` names the north, south and west variant.
String connectedObjectAssetPath(
  ObjectType objectType,
  Set<CardinalDirection> connectedSides,
) =>
    '$objectPicturesDirectory/${objectType.name}/${_maskOf(connectedSides)}'
    '$objectPictureFileExtension';
