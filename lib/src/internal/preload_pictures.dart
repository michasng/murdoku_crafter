import 'package:flutter/services.dart';

import '../domain/index.dart';
import 'multi_cell_object_asset_paths.dart';
import 'object_asset_path.dart';
import 'preload_image.dart';
import 'window_asset_path.dart';

Future<void> preloadPictures({AssetBundle? bundle}) async {
  final objectAssetPaths = <String>{
    for (final objectType in ObjectType.values) ...[
      for (final variant in objectType.variants)
        if (variant.isMultiCell)
          ...multiCellObjectAssetPaths(objectType, variant)
        else
          objectAssetPath(variant),
    ],
    for (final orientation in BorderEdgeOrientation.values)
      windowAssetPath(orientation),
  };
  for (final assetPath in objectAssetPaths) {
    await preloadImage(assetPath, bundle: bundle);
  }
}
