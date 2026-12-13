import 'package:flutter/services.dart';

import 'asset_path_source.dart';

final class BundleAssetPathSource implements AssetPathSource {
  BundleAssetPathSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  @override
  Future<List<String>> listAssetPaths() async =>
      (await AssetManifest.loadFromAssetBundle(_bundle)).listAssets();
}
