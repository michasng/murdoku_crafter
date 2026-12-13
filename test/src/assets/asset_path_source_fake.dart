import 'package:murdoku_crafter/src/assets/index.dart';

/// An [AssetPathSource] listing a fixed set of asset paths.
final class AssetPathSourceFake implements AssetPathSource {
  /// Creates the fake listing [assetPaths].
  const AssetPathSourceFake(this.assetPaths);

  /// The paths this source reports.
  final List<String> assetPaths;

  @override
  Future<List<String>> listAssetPaths() async => assetPaths;
}
