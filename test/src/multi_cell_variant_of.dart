import 'package:murdoku_crafter/src/domain/index.dart';

/// The first variant of [objectType] that spans several cells.
ObjectVariant multiCellVariantOf(ObjectType objectType) =>
    objectType.variants.firstWhere((variant) => variant.isMultiCell);
