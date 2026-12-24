import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../domain/index.dart';
import '../internal/multi_cell_object_asset_paths.dart';
import '../internal/object_asset_path.dart';
import 'cell_brightness_cache.dart';
import 'rgba_pixels.dart';

Future<CellBrightnessCache> loadCellBrightnessCache({
  required Map<AreaTexture, List<ui.Image>> areaTextureFrames,
  AssetBundle? bundle,
}) async {
  final effectiveBundle = bundle ?? rootBundle;
  final (areaTexturePixels, objectPixelsByAssetPath) = await (
    _extractAreaTexturePixels(areaTextureFrames),
    _loadObjectPixels(effectiveBundle),
  ).wait;
  return CellBrightnessCache(
    areaTexturePixels: areaTexturePixels,
    objectPixelsByAssetPath: objectPixelsByAssetPath,
  );
}

Future<Map<AreaTexture, RgbaPixels>> _extractAreaTexturePixels(
  Map<AreaTexture, List<ui.Image>> areaTextureFrames,
) async {
  final entries = await Future.wait([
    for (final MapEntry(key: texture, value: frames)
        in areaTextureFrames.entries)
      if (frames.isNotEmpty) _extractAreaTextureEntry(texture, frames.first),
  ]);
  return Map.fromEntries(entries.nonNulls);
}

Future<MapEntry<AreaTexture, RgbaPixels>?> _extractAreaTextureEntry(
  AreaTexture texture,
  ui.Image image,
) async {
  final pixels = await _extractPixels(image);
  return pixels == null ? null : MapEntry(texture, pixels);
}

Future<Map<String, RgbaPixels>> _loadObjectPixels(AssetBundle bundle) async {
  final assetPaths = <String>{
    for (final objectType in ObjectType.values)
      if (!objectType.isEdgeObject)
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
