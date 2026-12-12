import 'package:flutter_svg/flutter_svg.dart';

import '../domain/index.dart';
import 'avatar_asset_path.dart';
import 'multi_cell_object_asset_paths.dart';
import 'object_asset_path.dart';
import 'preload_image.dart';
import 'window_asset_path.dart';

/// Loads every avatar and object picture so that rendering finds them cached.
Future<void> preloadPictures() async {
  final avatarAssetPaths = [
    for (final avatar in Avatar.values) avatarAssetPath(avatar),
  ];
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
  for (final assetPath in avatarAssetPaths) {
    final pictureInfo = await vg.loadPicture(SvgAssetLoader(assetPath), null);
    pictureInfo.picture.dispose();
  }
  for (final assetPath in objectAssetPaths) {
    await preloadImage(assetPath);
  }
}
