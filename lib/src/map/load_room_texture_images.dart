import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../domain/index.dart';

// Vertical spritesheets hold one frame per square; static textures are a single square.
Future<Map<RoomTexture, List<ui.Image>>> loadRoomTextureImages(
  List<RoomTexture> textures, {
  AssetBundle? bundle,
}) async {
  final effectiveBundle = bundle ?? rootBundle;
  final entries = await Future.wait(
    textures.map(
      (texture) async =>
          MapEntry(texture, await _loadTextureFrames(effectiveBundle, texture)),
    ),
  );
  return Map.fromEntries(entries);
}

Future<List<ui.Image>> _loadTextureFrames(
  AssetBundle bundle,
  RoomTexture texture,
) async {
  final data = await bundle.load(
    '${RoomTexture.assetFolder}/${texture.fileName}.png',
  );
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final sheet = (await codec.getNextFrame()).image;
  codec.dispose();
  final frameSizePixels = sheet.width;
  final frames = await Future.wait([
    for (var row = 0; row < sheet.height ~/ frameSizePixels; row++)
      _cropFrame(sheet, row, frameSizePixels),
  ]);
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
