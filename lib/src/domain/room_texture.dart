import '../assets/index.dart';

const _defaultFrameDuration = Duration(milliseconds: 100);
const _frameDurationByFileName = {'magma': Duration(milliseconds: 400)};

/// A tileable texture that fills a room on the map, identified by the file
/// name of its image in assets/rooms, without extension.
class RoomTexture {
  /// Creates the texture of the image named [fileName].
  const RoomTexture(this.fileName);

  /// The texture used for new rooms and as fallback for unknown textures.
  static const defaultTexture = RoomTexture('gras_wald');

  /// The folder holding the texture images.
  static const assetFolder = 'assets/rooms';

  /// The file name of the texture image, without extension.
  final String fileName;

  /// The name shown to users, e.g. "Bretter Eiche".
  String get displayName => formatAssetName(fileName);

  /// How long each frame of an animated spritesheet shows.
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
