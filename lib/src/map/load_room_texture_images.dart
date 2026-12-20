import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../domain/index.dart';

const _bytesPerPixel = 4;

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
  final codec = await ui.instantiateImageCodec(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
  final sheet = (await codec.getNextFrame()).image;
  codec.dispose();
  final frameSizePixels = sheet.width;
  final frameCount = sheet.height ~/ frameSizePixels;
  if (frameCount == 0) {
    sheet.dispose();
    return const [];
  }
  if (frameCount == 1) {
    return [sheet];
  }
  // Slice raw pixels rather than rasterizing via a recorded picture so frames
  // remain valid after the source spritesheet is disposed on all backends.
  final byteData = await sheet.toByteData(format: ui.ImageByteFormat.rawRgba);
  sheet.dispose();
  if (byteData == null) {
    throw StateError(
      'Failed to read raw pixels for room texture "${texture.fileName}".',
    );
  }
  final sheetBytes = byteData.buffer.asUint8List(
    byteData.offsetInBytes,
    byteData.lengthInBytes,
  );
  final frameByteLength = frameSizePixels * frameSizePixels * _bytesPerPixel;
  return Future.wait([
    for (var row = 0; row < frameCount; row++)
      _decodeFramePixels(
        sheetBytes.sublist(row * frameByteLength, (row + 1) * frameByteLength),
        frameSizePixels,
      ),
  ]);
}

Future<ui.Image> _decodeFramePixels(Uint8List pixels, int frameSizePixels) {
  final completer = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    pixels,
    frameSizePixels,
    frameSizePixels,
    ui.PixelFormat.rgba8888,
    completer.complete,
  );
  return completer.future;
}
