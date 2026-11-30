import '../domain/index.dart';
import '../internal/object_pictures_directory.dart';

part 'mask_bit_order.dart';
part 'mask_of.dart';

/// The asset path of the connected-texture variant of [objectType] for the
/// given [connectedSides] and [connectedCorners], named by an eight-bit
/// mask: the sides in north, east, south, west bit order, then the pocket
/// corners in north-east, south-east, south-west, north-west bit order;
/// e.g. `11001000` names the north and east variant with a pocket at its
/// north-east corner.
String connectedObjectAssetPath(
  ObjectType objectType,
  Set<CardinalDirection> connectedSides,
  Set<CellCorner> connectedCorners,
) =>
    '$objectPicturesDirectory/${objectType.name}/'
    '${_maskOf(connectedSides, connectedCorners)}'
    '$objectPictureFileExtension';
