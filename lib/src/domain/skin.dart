import '../assets/index.dart';

class Skin {
  const Skin(this.fileName);

  static const defaultSkin = Skin('steve');

  static const assetFolder = 'assets/persons';

  final String fileName;

  String get displayName => formatAssetName(fileName);

  @override
  bool operator ==(Object other) => other is Skin && other.fileName == fileName;

  @override
  int get hashCode => fileName.hashCode;

  @override
  String toString() => 'Skin($fileName)';
}
