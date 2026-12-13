import 'package:murdoku_crafter/src/domain/index.dart';

ObjectVariant multiCellVariantOf(ObjectType objectType) =>
    objectType.variants.firstWhere((variant) => variant.isMultiCell);
