import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

// Imports the picture files directly: importing the map module's index
// here, while the map view imports this module's index, would make the
// two modules import each other.
import '../map/object_part_picture.dart';
import '../map/object_picture.dart';
import 'object_texture.dart';

/// The object texture showing each object type's standalone picture,
/// or the cell's oriented part picture for multi-cell objects.
final class PlainObjectTexture extends ObjectTexture {
  /// Creates the plain object texture.
  const PlainObjectTexture();

  @override
  Widget pictureOf({
    required Puzzle puzzle,
    required ObjectType objectType,
    required CellPosition position,
    required double sizePixels,
  }) {
    if (objectType.isMultiCell) {
      final cell = puzzle.cellAt(position);
      return ObjectPartPicture(
        objectType: objectType,
        orientation: cell.objectOrientation ?? ObjectType.defaultOrientation,
        partIndex: cell.objectPartIndex ?? 0,
        sizePixels: sizePixels,
      );
    }
    return ObjectPicture(objectType: objectType, sizePixels: sizePixels);
  }
}
