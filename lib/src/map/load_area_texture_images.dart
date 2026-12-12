import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../domain/index.dart';

/// Decodes every area texture's PNG asset to a square, tileable image;
/// vertical spritesheets keep only their first frame.
Future<Map<AreaTexture, ui.Image>> loadAreaTextureImages() async => {
  for (final texture in AreaTexture.values)
    texture: await _loadTextureImage(texture),
};

Future<ui.Image> _loadTextureImage(AreaTexture texture) async {
  final data = await rootBundle.load(
    'assets/textures/${texture.assetName}.png',
  );
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final sheet = (await codec.getNextFrame()).image;
  codec.dispose();
  final frameSizePixels = sheet.width;
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawImage(sheet, ui.Offset.zero, ui.Paint());
  final picture = recorder.endRecording();
  final frame = await picture.toImage(frameSizePixels, frameSizePixels);
  picture.dispose();
  sheet.dispose();
  return frame;
}
