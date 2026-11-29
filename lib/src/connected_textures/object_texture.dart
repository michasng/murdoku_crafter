import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

/// Decides the picture shown for an object at a cell of a puzzle's map.
abstract class ObjectTexture {
  /// Creates an object texture.
  const ObjectTexture();

  /// The picture of the [objectType] at [position] of [puzzle]'s map,
  /// [sizePixels] wide and high.
  Widget pictureOf({
    required Puzzle puzzle,
    required ObjectType objectType,
    required CellPosition position,
    required double sizePixels,
  });
}
