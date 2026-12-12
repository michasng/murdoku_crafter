import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/object_part_asset_path.dart';

/// The picture of part [partIndex] of multi-cell [variant] of [objectType] facing
/// [orientation], [sizePixels] wide and high.
class ObjectPartPicture extends StatelessWidget {
  /// Creates the picture of one part of a multi-cell object.
  const ObjectPartPicture({
    super.key,
    required this.objectType,
    required this.variant,
    required this.orientation,
    required this.partIndex,
    required this.sizePixels,
    this.excludeFromSemantics = false,
  });

  /// The kind of multi-cell object drawn.
  final ObjectType objectType;

  /// The multi-cell variant of [objectType] drawn.
  final ObjectVariant variant;

  /// The orientation of the object.
  final CardinalDirection orientation;

  /// The zero-based part index within [variant]'s footprint.
  final int partIndex;

  /// The width and height of the picture.
  final double sizePixels;

  /// Whether to omit the per-part semantic label (e.g. when composed inside
  /// a labelled parent [ObjectPicture]).
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) => Image.asset(
    objectPartAssetPath(objectType, variant, orientation, partIndex),
    width: sizePixels,
    height: sizePixels,
    fit: BoxFit.fill,
    filterQuality: FilterQuality.none,
    excludeFromSemantics: excludeFromSemantics,
    semanticLabel: excludeFromSemantics ? null : objectType.germanNoun,
  );
}
