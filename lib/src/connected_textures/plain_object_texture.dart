import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

// Imports the picture file directly: importing the map module's index
// here, while the map view imports this module's index, would make the
// two modules import each other.
import '../map/object_picture.dart';
import 'object_texture.dart';

/// The object texture showing each object type's standalone picture,
/// regardless of the cell.
final class PlainObjectTexture extends ObjectTexture {
  /// Creates the plain object texture.
  const PlainObjectTexture();

  @override
  Widget pictureOf({
    required Puzzle puzzle,
    required ObjectType objectType,
    required CellPosition position,
    required double sizePixels,
  }) => ObjectPicture(objectType: objectType, sizePixels: sizePixels);
}
