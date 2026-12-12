import 'package:flutter/services.dart';

import 'asset_path_source.dart';

/// An [AssetPathSource] backed by the build-time asset manifest of [bundle].
final class BundleAssetPathSource implements AssetPathSource {
  /// Reads the manifest of [bundle], by default the app's root bundle.
  BundleAssetPathSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  @override
  Future<List<String>> listAssetPaths() async =>
      (await AssetManifest.loadFromAssetBundle(_bundle)).listAssets();
}
