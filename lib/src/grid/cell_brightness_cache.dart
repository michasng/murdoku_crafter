import 'dart:math';
import 'dart:ui' as ui;

import '../domain/index.dart';
import '../internal/object_asset_path.dart';
import '../internal/object_part_asset_path.dart';
import 'rgba_pixels.dart';

typedef _ObjectCellCacheKey = (AreaTexture, ObjectVariant, int?);

class CellBrightnessCache {
  CellBrightnessCache({
    required this._areaTexturePixels,
    required this._objectPixelsByAssetPath,
  });

  CellBrightnessCache.empty()
    : _areaTexturePixels = const {},
      _objectPixelsByAssetPath = const {};

  static const _bytesPerPixel = 4;

  static const _maxChannelValue = 255.0;

  final Map<AreaTexture, RgbaPixels> _areaTexturePixels;

  final Map<String, RgbaPixels> _objectPixelsByAssetPath;

  final Map<AreaTexture, ui.Brightness> _areaBrightnessCache = {};

  final Map<_ObjectCellCacheKey, ui.Brightness> _objectCellBrightnessCache = {};

  ui.Brightness? resolveBrightness({
    required AreaTexture areaTexture,
    ObjectType? objectType,
    ObjectVariant? objectVariant,
    CardinalDirection? objectOrientation,
    int? objectPartIndex,
  }) {
    if (objectType == null || objectType.isEdgeObject) {
      return _resolveAreaBrightness(areaTexture);
    }
    final variant = objectVariant ?? objectType.defaultVariant;
    final partIndex = variant.isMultiCell ? (objectPartIndex ?? 0) : null;
    final cacheKey = (areaTexture, variant, partIndex);
    final cached = _objectCellBrightnessCache[cacheKey];
    if (cached != null) return cached;
    final areaPixels = _findAreaPixels(areaTexture);
    final assetPath = partIndex != null
        ? objectPartAssetPath(
            objectType,
            variant,
            objectOrientation ?? ObjectType.defaultOrientation,
            partIndex,
          )
        : objectAssetPath(variant);
    final objectPixels = _objectPixelsByAssetPath[assetPath];
    if (objectPixels == null) return _resolveAreaBrightness(areaTexture);
    final brightness = areaPixels == null
        ? _computePixelsBrightness(objectPixels)
        : _computeCompositedBrightness(areaPixels, objectPixels);
    _objectCellBrightnessCache[cacheKey] = brightness;
    return brightness;
  }

  ui.Brightness? _resolveAreaBrightness(AreaTexture areaTexture) {
    final cached = _areaBrightnessCache[areaTexture];
    if (cached != null) return cached;
    final areaPixels = _findAreaPixels(areaTexture);
    if (areaPixels == null) return null;
    final brightness = _computePixelsBrightness(areaPixels);
    _areaBrightnessCache[areaTexture] = brightness;
    return brightness;
  }

  RgbaPixels? _findAreaPixels(AreaTexture areaTexture) =>
      _areaTexturePixels[areaTexture] ??
      _areaTexturePixels[AreaTexture.defaultTexture];

  ui.Brightness _computeCompositedBrightness(
    RgbaPixels areaPixels,
    RgbaPixels objectPixels,
  ) {
    final width = max(areaPixels.width, objectPixels.width);
    final height = max(areaPixels.height, objectPixels.height);
    var lumaSum = 0.0;
    for (var y = 0; y < height; y++) {
      final areaRow = y * areaPixels.height ~/ height;
      final objectRow = y * objectPixels.height ~/ height;
      for (var x = 0; x < width; x++) {
        final areaColumn = x * areaPixels.width ~/ width;
        final objectColumn = x * objectPixels.width ~/ width;
        final areaOffset =
            (areaRow * areaPixels.width + areaColumn) * _bytesPerPixel;
        final (areaRed, areaGreen, areaBlue) = _blendOverWhite(
          areaPixels.bytes[areaOffset],
          areaPixels.bytes[areaOffset + 1],
          areaPixels.bytes[areaOffset + 2],
          areaPixels.bytes[areaOffset + 3],
        );
        final objectOffset =
            (objectRow * objectPixels.width + objectColumn) * _bytesPerPixel;
        final objectOpacity =
            objectPixels.bytes[objectOffset + 3] / _maxChannelValue;
        final red =
            objectPixels.bytes[objectOffset] * objectOpacity +
            areaRed * (1 - objectOpacity);
        final green =
            objectPixels.bytes[objectOffset + 1] * objectOpacity +
            areaGreen * (1 - objectOpacity);
        final blue =
            objectPixels.bytes[objectOffset + 2] * objectOpacity +
            areaBlue * (1 - objectOpacity);
        lumaSum += _computePerceivedLuma(red, green, blue);
      }
    }
    return _classifyLumaBrightness(lumaSum / (width * height));
  }

  ui.Brightness _computePixelsBrightness(RgbaPixels pixels) {
    final pixelCount = pixels.width * pixels.height;
    var lumaSum = 0.0;
    for (
      var offset = 0;
      offset < pixels.bytes.length;
      offset += _bytesPerPixel
    ) {
      final (red, green, blue) = _blendOverWhite(
        pixels.bytes[offset],
        pixels.bytes[offset + 1],
        pixels.bytes[offset + 2],
        pixels.bytes[offset + 3],
      );
      lumaSum += _computePerceivedLuma(red, green, blue);
    }
    return _classifyLumaBrightness(lumaSum / pixelCount);
  }

  (double, double, double) _blendOverWhite(
    int red,
    int green,
    int blue,
    int alpha,
  ) {
    final opacity = alpha / _maxChannelValue;
    final backdrop = _maxChannelValue * (1 - opacity);
    return (
      red * opacity + backdrop,
      green * opacity + backdrop,
      blue * opacity + backdrop,
    );
  }

  double _computePerceivedLuma(double red, double green, double blue) =>
      (0.2126 * red + 0.7152 * green + 0.0722 * blue) / _maxChannelValue;

  ui.Brightness _classifyLumaBrightness(double meanLuma) =>
      meanLuma >= 0.5 ? ui.Brightness.light : ui.Brightness.dark;
}
