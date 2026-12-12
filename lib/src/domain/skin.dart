import '../assets/index.dart';

/// The pixel-art image of a person, identified by the file name of its image
/// in assets/persons, without extension.
class Skin {
  /// Creates the skin of the image named [fileName].
  const Skin(this.fileName);

  /// The skin of persons without one and of unknown skins.
  static const defaultSkin = Skin('steve');

  /// The folder holding the skin images.
  static const assetFolder = 'assets/persons';

  /// The file name of the skin image, without extension.
  final String fileName;

  /// The name shown to users, e.g. "Steve".
  String get displayName => formatAssetName(fileName);

  @override
  bool operator ==(Object other) => other is Skin && other.fileName == fileName;

  @override
  int get hashCode => fileName.hashCode;

  @override
  String toString() => 'Skin($fileName)';
}
