import '../assets/index.dart';
import 'skin.dart';

Future<List<Skin>> listSkins(AssetPathSource source) async => [
  for (final name in await listAssetNames(source, Skin.assetFolder)) Skin(name),
];
