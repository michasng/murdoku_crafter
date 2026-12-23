import '../assets/index.dart';

class RoomTexture {
  const RoomTexture(this.fileName);

  static const defaultTexture = RoomTexture('gras_wald');

  static const assetFolder = 'assets/rooms';

  final String fileName;

  String get displayName => formatAssetName(fileName);

  Duration get frameDuration => switch (fileName) {
    'magma' => const Duration(milliseconds: 400),
    _ => const Duration(milliseconds: 100),
  };

  @override
  bool operator ==(Object other) =>
      other is RoomTexture && other.fileName == fileName;

  @override
  int get hashCode => fileName.hashCode;

  @override
  String toString() => 'RoomTexture($fileName)';
}
