import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/object_asset_path.dart';
import 'object_part_picture.dart';
import 'window_picture.dart';

/// The picture of an object of [objectType], [sizePixels] wide and high.
///
/// For multi-cell variants, composes all parts facing [orientation] scaled to
/// fit centered inside the square.
class ObjectPicture extends StatelessWidget {
  /// Creates the picture of [objectType].
  const ObjectPicture({
    super.key,
    required this.objectType,
    required this.sizePixels,
    this.variant,
    this.orientation = ObjectType.defaultOrientation,
  });

  /// The kind of object drawn.
  final ObjectType objectType;

  /// The width and height of the picture.
  final double sizePixels;

  /// The variant of [objectType] drawn; null for its default.
  final ObjectVariant? variant;

  /// The orientation in which a multi-cell object is composed.
  final CardinalDirection orientation;

  @override
  Widget build(BuildContext context) {
    if (objectType.isBorderObject) {
      return SizedBox.square(
        dimension: sizePixels,
        child: Center(
          child: WindowPicture(
            orientation: BorderEdgeOrientation.horizontal,
            cellSizePixels: sizePixels,
          ),
        ),
      );
    }
    final drawnVariant = variant ?? objectType.defaultVariant;
    if (!drawnVariant.isMultiCell) {
      return Image.asset(
        objectAssetPath(drawnVariant),
        width: sizePixels,
        height: sizePixels,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.none,
        semanticLabel: objectType.germanNoun,
      );
    }
    final rotatedOffsets = [
      for (final offset in drawnVariant.footprint) offset.rotated(orientation),
    ];
    final minColumn = rotatedOffsets
        .map((offset) => offset.columnDelta)
        .reduce(min);
    final maxColumn = rotatedOffsets
        .map((offset) => offset.columnDelta)
        .reduce(max);
    final minRow = rotatedOffsets.map((offset) => offset.rowDelta).reduce(min);
    final maxRow = rotatedOffsets.map((offset) => offset.rowDelta).reduce(max);
    final columnSpan = maxColumn - minColumn + 1;
    final rowSpan = maxRow - minRow + 1;
    final partSizePixels = sizePixels / max(columnSpan, rowSpan);
    return Semantics(
      label: objectType.germanNoun,
      child: SizedBox.square(
        dimension: sizePixels,
        child: Center(
          child: SizedBox(
            width: columnSpan * partSizePixels,
            height: rowSpan * partSizePixels,
            child: Stack(
              children: [
                for (final (partIndex, offset) in rotatedOffsets.indexed)
                  Positioned(
                    left: (offset.columnDelta - minColumn) * partSizePixels,
                    top: (offset.rowDelta - minRow) * partSizePixels,
                    width: partSizePixels,
                    height: partSizePixels,
                    child: ObjectPartPicture(
                      objectType: objectType,
                      variant: drawnVariant,
                      orientation: orientation,
                      partIndex: partIndex,
                      sizePixels: partSizePixels,
                      excludeFromSemantics: true,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
