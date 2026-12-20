import 'dart:math';
import 'dart:ui' as ui;

import '../domain/index.dart';
import '../internal/object_asset_path.dart';
import '../internal/object_part_asset_path.dart';
import 'rgba_pixels.dart';

typedef _ObjectCellCacheKey = (RoomTexture, ObjectVariant, int?);

const _bytesPerPixel = 4;
const _maxChannelValue = 255.0;
const _redLumaWeight = 0.2126;
const _greenLumaWeight = 0.7152;
const _blueLumaWeight = 0.0722;
const _lightBackgroundLumaThreshold = 0.5;

class CellBrightnessCache {
  CellBrightnessCache({
    required this._roomTexturePixels,
    required this._objectPixelsByAssetPath,
  });

  CellBrightnessCache.empty()
    : _roomTexturePixels = const {},
      _objectPixelsByAssetPath = const {};

  final Map<RoomTexture, RgbaPixels> _roomTexturePixels;

  final Map<String, RgbaPixels> _objectPixelsByAssetPath;

  final Map<RoomTexture, ui.Brightness> _roomBrightnessCache = {};

  final Map<_ObjectCellCacheKey, ui.Brightness> _objectCellBrightnessCache = {};

  ui.Brightness? resolveBrightness({
    required RoomTexture roomTexture,
    ObjectType? objectType,
    ObjectVariant? objectVariant,
    CardinalDirection? objectOrientation,
    int? objectPartIndex,
  }) {
    if (objectType == null || objectType.isBorderObject) {
      return _resolveRoomBrightness(roomTexture);
    }
    final variant = objectVariant ?? objectType.defaultVariant;
    final partIndex = variant.isMultiCell ? (objectPartIndex ?? 0) : null;
    final cacheKey = (roomTexture, variant, partIndex);
    final cached = _objectCellBrightnessCache[cacheKey];
    if (cached != null) return cached;
    final roomPixels = _findRoomPixels(roomTexture);
    final assetPath = partIndex != null
        ? objectPartAssetPath(
            objectType,
            variant,
            objectOrientation ?? ObjectType.defaultOrientation,
            partIndex,
          )
        : objectAssetPath(variant);
    final objectPixels = _objectPixelsByAssetPath[assetPath];
    if (objectPixels == null) return _resolveRoomBrightness(roomTexture);
    final brightness = roomPixels == null
        ? _computePixelsBrightness(objectPixels)
        : _computeCompositedBrightness(roomPixels, objectPixels);
    _objectCellBrightnessCache[cacheKey] = brightness;
    return brightness;
  }

  ui.Brightness? _resolveRoomBrightness(RoomTexture roomTexture) {
    final cached = _roomBrightnessCache[roomTexture];
    if (cached != null) return cached;
    final roomPixels = _findRoomPixels(roomTexture);
    if (roomPixels == null) return null;
    final brightness = _computePixelsBrightness(roomPixels);
    _roomBrightnessCache[roomTexture] = brightness;
    return brightness;
  }

  RgbaPixels? _findRoomPixels(RoomTexture roomTexture) =>
      _roomTexturePixels[roomTexture] ??
      _roomTexturePixels[RoomTexture.defaultTexture];

  ui.Brightness _computeCompositedBrightness(
    RgbaPixels roomPixels,
    RgbaPixels objectPixels,
  ) {
    final width = max(roomPixels.width, objectPixels.width);
    final height = max(roomPixels.height, objectPixels.height);
    var lumaSum = 0.0;
    for (var y = 0; y < height; y++) {
      final roomRow = y * roomPixels.height ~/ height;
      final objectRow = y * objectPixels.height ~/ height;
      for (var x = 0; x < width; x++) {
        final roomColumn = x * roomPixels.width ~/ width;
        final objectColumn = x * objectPixels.width ~/ width;
        final roomOffset =
            (roomRow * roomPixels.width + roomColumn) * _bytesPerPixel;
        final (roomRed, roomGreen, roomBlue) = _blendOverWhite(
          roomPixels.bytes[roomOffset],
          roomPixels.bytes[roomOffset + 1],
          roomPixels.bytes[roomOffset + 2],
          roomPixels.bytes[roomOffset + 3],
        );
        final objectOffset =
            (objectRow * objectPixels.width + objectColumn) * _bytesPerPixel;
        final objectOpacity =
            objectPixels.bytes[objectOffset + 3] / _maxChannelValue;
        final red =
            objectPixels.bytes[objectOffset] * objectOpacity +
            roomRed * (1 - objectOpacity);
        final green =
            objectPixels.bytes[objectOffset + 1] * objectOpacity +
            roomGreen * (1 - objectOpacity);
        final blue =
            objectPixels.bytes[objectOffset + 2] * objectOpacity +
            roomBlue * (1 - objectOpacity);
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
      (_redLumaWeight * red +
          _greenLumaWeight * green +
          _blueLumaWeight * blue) /
      _maxChannelValue;

  ui.Brightness _classifyLumaBrightness(double meanLuma) =>
      meanLuma >= _lightBackgroundLumaThreshold
      ? ui.Brightness.light
      : ui.Brightness.dark;
}
