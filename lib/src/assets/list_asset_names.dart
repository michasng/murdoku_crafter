import 'asset_path_source.dart';

Future<List<String>> listAssetNames(
  AssetPathSource source,
  String folder,
) async {
  const pngExtension = '.png';
  final prefix = '$folder/';
  final names = [
    for (final path in await source.listAssetPaths())
      if (path.startsWith(prefix) &&
          path.endsWith(pngExtension) &&
          !path.substring(prefix.length).contains('/'))
        path.substring(prefix.length, path.length - pngExtension.length),
  ]..sort();
  return names;
}
