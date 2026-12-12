/// Provides the paths of all assets bundled with the app.
abstract interface class AssetPathSource {
  /// Every bundled asset path, e.g. `assets/rooms/sand.png`.
  Future<List<String>> listAssetPaths();
}
