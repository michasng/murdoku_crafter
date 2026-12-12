import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../domain/index.dart';

/// Decodes every room texture's PNG asset to its ordered square frames;
/// vertical spritesheets are sliced into one frame per square, static
/// textures have a single frame.
Future<Map<RoomTexture, List<ui.Image>>> loadRoomTextureImages() async => {
  for (final texture in RoomTexture.values)
    texture: await _loadTextureFrames(texture),
};

Future<List<ui.Image>> _loadTextureFrames(RoomTexture texture) async {
  final data = await rootBundle.load('assets/rooms/${texture.assetName}.png');
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final sheet = (await codec.getNextFrame()).image;
  codec.dispose();
  final frameSizePixels = sheet.width;
  final frames = [
    for (var row = 0; row < sheet.height ~/ frameSizePixels; row++)
      await _cropFrame(sheet, row, frameSizePixels),
  ];
  sheet.dispose();
  return frames;
}

Future<ui.Image> _cropFrame(
  ui.Image sheet,
  int row,
  int frameSizePixels,
) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawImage(
    sheet,
    ui.Offset(0, -(row * frameSizePixels).toDouble()),
    ui.Paint(),
  );
  final picture = recorder.endRecording();
  final frame = await picture.toImage(frameSizePixels, frameSizePixels);
  picture.dispose();
  return frame;
}
