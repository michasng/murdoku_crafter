import '../assets/index.dart';

const _defaultFrameDuration = Duration(milliseconds: 100);
const _frameDurationByFileName = {'magma': Duration(milliseconds: 400)};

class RoomTexture {
  const RoomTexture(this.fileName);

  static const defaultTexture = RoomTexture('gras_wald');

  static const assetFolder = 'assets/rooms';

  final String fileName;

  String get displayName => formatAssetName(fileName);

  Duration get frameDuration =>
      _frameDurationByFileName[fileName] ?? _defaultFrameDuration;

  @override
  bool operator ==(Object other) =>
      other is RoomTexture && other.fileName == fileName;

  @override
  int get hashCode => fileName.hashCode;

  @override
  String toString() => 'RoomTexture($fileName)';
}
