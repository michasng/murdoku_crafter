import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/resolve_object_part_asset.dart';

/// The picture of part [partIndex] of multi-cell [objectType] facing
/// [orientation], [sizePixels] wide and high.
class ObjectPartPicture extends StatelessWidget {
  /// Creates the picture of one part of a multi-cell object.
  const ObjectPartPicture({
    super.key,
    required this.objectType,
    required this.orientation,
    required this.partIndex,
    required this.sizePixels,
    this.excludeFromSemantics = false,
  });

  /// The kind of multi-cell object drawn.
  final ObjectType objectType;

  /// The orientation of the object.
  final CardinalDirection orientation;

  /// The zero-based part index within [objectType]'s footprint.
  final int partIndex;

  /// The width and height of the picture.
  final double sizePixels;

  /// Whether to omit the per-part semantic label (e.g. when composed inside
  /// a labelled parent [ObjectPicture]).
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) {
    final (:assetPath, :isMirroredHorizontally) = resolveObjectPartAsset(
      objectType,
      orientation,
      partIndex,
    );
    final picture = SvgPicture.asset(
      assetPath,
      width: sizePixels,
      height: sizePixels,
      excludeFromSemantics: excludeFromSemantics,
      semanticsLabel: excludeFromSemantics ? null : objectType.germanNoun,
    );
    if (!isMirroredHorizontally) return picture;
    return Transform.flip(flipX: true, child: picture);
  }
}
