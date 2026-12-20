import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../domain/index.dart';
import '../internal/multi_cell_object_asset_paths.dart';
import '../internal/object_asset_path.dart';
import 'cell_brightness_cache.dart';
import 'rgba_pixels.dart';

Future<CellBrightnessCache> loadCellBrightnessCache({
  required Map<RoomTexture, List<ui.Image>> roomTextureFrames,
  AssetBundle? bundle,
}) async {
  final effectiveBundle = bundle ?? rootBundle;
  final (roomTexturePixels, objectPixelsByAssetPath) = await (
    _extractRoomTexturePixels(roomTextureFrames),
    _loadObjectPixels(effectiveBundle),
  ).wait;
  return CellBrightnessCache(
    roomTexturePixels: roomTexturePixels,
    objectPixelsByAssetPath: objectPixelsByAssetPath,
  );
}

Future<Map<RoomTexture, RgbaPixels>> _extractRoomTexturePixels(
  Map<RoomTexture, List<ui.Image>> roomTextureFrames,
) async {
  final entries = await Future.wait([
    for (final MapEntry(key: texture, value: frames)
        in roomTextureFrames.entries)
      if (frames.isNotEmpty) _extractRoomTextureEntry(texture, frames.first),
  ]);
  return Map.fromEntries(entries.nonNulls);
}

Future<MapEntry<RoomTexture, RgbaPixels>?> _extractRoomTextureEntry(
  RoomTexture texture,
  ui.Image image,
) async {
  final pixels = await _extractPixels(image);
  return pixels == null ? null : MapEntry(texture, pixels);
}

Future<Map<String, RgbaPixels>> _loadObjectPixels(AssetBundle bundle) async {
  final assetPaths = <String>{
    for (final objectType in ObjectType.values)
      if (!objectType.isBorderObject)
        for (final variant in objectType.variants)
          if (variant.isMultiCell)
            ...multiCellObjectAssetPaths(objectType, variant)
          else
            objectAssetPath(variant),
  };
  final entries = await Future.wait(
    assetPaths.map((assetPath) async {
      final pixels = await _loadAssetPixels(bundle, assetPath);
      return pixels == null ? null : MapEntry(assetPath, pixels);
    }),
  );
  return Map.fromEntries(entries.nonNulls);
}

Future<RgbaPixels?> _loadAssetPixels(
  AssetBundle bundle,
  String assetPath,
) async {
  final data = await bundle.load(assetPath);
  final codec = await ui.instantiateImageCodec(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  final pixels = await _extractPixels(image);
  image.dispose();
  return pixels;
}

Future<RgbaPixels?> _extractPixels(ui.Image image) async {
  final byteData = await image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  );
  if (byteData == null) return null;
  return RgbaPixels(
    width: image.width,
    height: image.height,
    bytes: byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    ),
  );
}
