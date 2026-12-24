import '../assets/index.dart';

class AreaTexture {
  const AreaTexture(this.fileName);

  static const defaultTexture = AreaTexture('gras_wald');

  static const assetFolder = 'assets/areas';

  final String fileName;

  String get displayName => formatAssetName(fileName);

  Duration get frameDuration => switch (fileName) {
    'magma' => const Duration(milliseconds: 400),
    _ => const Duration(milliseconds: 100),
  };

  @override
  bool operator ==(Object other) =>
      other is AreaTexture && other.fileName == fileName;

  @override
  int get hashCode => fileName.hashCode;

  @override
  String toString() => 'AreaTexture($fileName)';
}
