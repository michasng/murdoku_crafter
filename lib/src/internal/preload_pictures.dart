import 'package:flutter_svg/flutter_svg.dart';

import '../connected_textures/index.dart';
import '../domain/index.dart';
import 'avatar_asset_path.dart';
import 'multi_cell_object_asset_paths.dart';
import 'object_asset_path.dart';

/// Loads every avatar and object picture so that rendering finds them cached.
Future<void> preloadPictures() async {
  final assetPaths = <String>{
    for (final avatar in Avatar.values) avatarAssetPath(avatar),
    for (final objectType in ObjectType.values) ...[
      if (objectType.isMultiCell)
        ...multiCellObjectAssetPaths(objectType)
      else
        objectAssetPath(objectType),
      if (objectType.hasConnectedTextures)
        ...connectedObjectAssetPaths(objectType),
    ],
  };
  for (final assetPath in assetPaths) {
    final pictureInfo = await vg.loadPicture(SvgAssetLoader(assetPath), null);
    pictureInfo.picture.dispose();
  }
}
