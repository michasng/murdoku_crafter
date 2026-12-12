import '../assets/index.dart';
import 'skin.dart';

/// The skins found in the persons folder of [source], sorted alphabetically.
Future<List<Skin>> listSkins(AssetPathSource source) async => [
  for (final name in await listAssetNames(source, Skin.assetFolder)) Skin(name),
];
