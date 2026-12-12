import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../domain/index.dart';

/// Decodes the PNG asset of each of [skins], of any resolution.
Future<Map<Skin, ui.Image>> loadSkinImages(List<Skin> skins) async => {
  for (final skin in skins) skin: await _loadImage(skin),
};

Future<ui.Image> _loadImage(Skin skin) async {
  final data = await rootBundle.load(
    '${Skin.assetFolder}/${skin.fileName}.png',
  );
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  return image;
}
