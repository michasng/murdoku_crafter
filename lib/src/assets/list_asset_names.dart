import 'asset_path_source.dart';

const _pngExtension = '.png';

/// The names, without extension, of the PNGs directly inside [folder] of
/// [source], sorted alphabetically.
Future<List<String>> listAssetNames(
  AssetPathSource source,
  String folder,
) async {
  final prefix = '$folder/';
  final names = [
    for (final path in await source.listAssetPaths())
      if (path.startsWith(prefix) &&
          path.endsWith(_pngExtension) &&
          !path.substring(prefix.length).contains('/'))
        path.substring(prefix.length, path.length - _pngExtension.length),
  ]..sort();
  return names;
}
