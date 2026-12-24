import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/object_part_asset_path.dart';

class ObjectPartPicture extends StatelessWidget {
  const ObjectPartPicture({
    super.key,
    required this.objectType,
    required this.variant,
    required this.orientation,
    required this.partIndex,
    required this.sizePixels,
    this.excludeFromSemantics = false,
  });

  final ObjectType objectType;

  final ObjectVariant variant;

  final CardinalDirection orientation;

  final int partIndex;

  final double sizePixels;

  // Parts of an object composed inside a labelled parent would otherwise be announced repeatedly.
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
