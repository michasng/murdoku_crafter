import '../assets/index.dart';
import 'area_texture.dart';

Future<List<AreaTexture>> listAreaTextures(AssetPathSource source) async => [
  for (final name in await listAssetNames(source, AreaTexture.assetFolder))
    AreaTexture(name),
];
