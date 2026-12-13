import 'package:murdoku_crafter/src/assets/index.dart';

final class AssetPathSourceFake implements AssetPathSource {
  const AssetPathSourceFake(this.assetPaths);

  final List<String> assetPaths;

  @override
  Future<List<String>> listAssetPaths() async => assetPaths;
}
