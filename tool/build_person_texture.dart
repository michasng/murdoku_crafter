import 'package:image/image.dart' as img;

enum SkinModel { wide, slim }

const minPersonSpriteSheetSize = 64;

// Legacy skins have no outer body overlay layer.
const legacyPersonSpriteSheetHeight = 32;

// Overlay inflation is in whole output pixels, so this must be a multiple of 4.
const personTextureBaseScale = 8;

// Minecraft inflates the head overlay by half a skin pixel on each side and
// all other overlays by a quarter.
const _headOverlayInflationDivisor = 2;
const _bodyOverlayInflationDivisor = 4;
const _frontViewWidthSkinPixels = 16;
const _frontViewHeightSkinPixels = 32;

// Leaves room for the head overlay, which overhangs the most.
const personTexturePadding =
    personTextureBaseScale ~/ _headOverlayInflationDivisor;

const personOutputTextureWidth =
    _frontViewWidthSkinPixels * personTextureBaseScale +
    2 * personTexturePadding;

const personOutputTextureHeight =
    _frontViewHeightSkinPixels * personTextureBaseScale +
    2 * personTexturePadding;

const _rgbaChannelCount = 4;
const _maxChannelValue = 255;
const _limbHeight = 12;
const _wideArmWidth = 4;
const _slimArmWidth = 3;
const _bodyTargetX = 4;
const _armAndBodyTargetY = 8;
const _leftArmTargetX = 12;

typedef _SkinPart = ({
  int baseX,
  int baseY,
  int overlayX,
  int overlayY,
  int width,
  int height,
  int targetX,
  int targetY,
  int overlayInflationDivisor,
});

// Drawn last, so its overlay covers all other overlays.
const _headPart = (
  baseX: 8,
  baseY: 8,
  overlayX: 40,
  overlayY: 8,
  width: 8,
  height: 8,
  targetX: 4,
  targetY: 0,
  overlayInflationDivisor: _headOverlayInflationDivisor,
);

// Drawn first, so the body overlay is covered by all other overlays.
const _sharedParts = <_SkinPart>[
  // Body
  (
    baseX: 20,
    baseY: 20,
    overlayX: 20,
    overlayY: 36,
    width: 8,
    height: 12,
    targetX: _bodyTargetX,
    targetY: _armAndBodyTargetY,
    overlayInflationDivisor: _bodyOverlayInflationDivisor,
  ),
  // Right leg (viewer's left)
  (
    baseX: 4,
    baseY: 20,
    overlayX: 4,
    overlayY: 36,
    width: 4,
    height: 12,
    targetX: 4,
    targetY: 20,
    overlayInflationDivisor: _bodyOverlayInflationDivisor,
  ),
  // Left leg (viewer's right)
  (
    baseX: 20,
    baseY: 52,
    overlayX: 4,
    overlayY: 52,
    width: 4,
    height: 12,
    targetX: 8,
    targetY: 20,
    overlayInflationDivisor: _bodyOverlayInflationDivisor,
  ),
];

typedef _PixelRect = ({int x, int y, int width, int height});

const _wideOnlyArmBackRegions = <_PixelRect>[
  // Right arm back columns used only by 4-pixel-wide arms
  (x: 54, y: 20, width: 2, height: 12),
  // Left arm back columns used only by 4-pixel-wide arms
  (x: 46, y: 52, width: 2, height: 12),
];

// Without an explicit model, slim skins are detected by transparent
// wide-only back-arm columns.
img.Image buildPersonTexture(img.Image spriteSheet, {SkinModel? model}) {
  final isLegacy =
      spriteSheet.width >= minPersonSpriteSheetSize &&
      spriteSheet.height == legacyPersonSpriteSheetHeight;
  if (!isLegacy &&
      (spriteSheet.width < minPersonSpriteSheetSize ||
          spriteSheet.height < minPersonSpriteSheetSize)) {
    throw ArgumentError(
      'Skin sprite sheet must be at least '
      '${minPersonSpriteSheetSize}x$minPersonSpriteSheetSize pixels, or '
      '${minPersonSpriteSheetSize}x$legacyPersonSpriteSheetHeight for legacy '
      'skins '
      '(got ${spriteSheet.width}x${spriteSheet.height}).',
    );
  }

  final converted = spriteSheet.convert(
    format: img.Format.uint8,
    numChannels: _rgbaChannelCount,
  );
  final normalized = isLegacy ? _upgradeLegacySheet(converted) : converted;
  final resolvedModel =
      model ?? (isLegacy ? SkinModel.wide : _detectSkinModel(normalized));
  final canvas = img.Image(
    width: personOutputTextureWidth,
    height: personOutputTextureHeight,
    numChannels: _rgbaChannelCount,
  );

  final armWidth = switch (resolvedModel) {
    SkinModel.wide => _wideArmWidth,
    SkinModel.slim => _slimArmWidth,
  };
  final armParts = <_SkinPart>[
    // Right arm (viewer's left)
    (
      baseX: 44,
      baseY: 20,
      overlayX: 44,
      overlayY: 36,
      width: armWidth,
      height: 12,
      targetX: _bodyTargetX - armWidth,
      targetY: _armAndBodyTargetY,
      overlayInflationDivisor: _bodyOverlayInflationDivisor,
    ),
    // Left arm (viewer's right)
    (
      baseX: 36,
      baseY: 52,
      overlayX: 52,
      overlayY: 52,
      width: armWidth,
      height: 12,
      targetX: _leftArmTargetX,
      targetY: _armAndBodyTargetY,
      overlayInflationDivisor: _bodyOverlayInflationDivisor,
    ),
  ];

  final parts = [..._sharedParts, ...armParts, _headPart];
  for (final part in parts) {
    _compositeScaled(
      source: normalized,
      target: canvas,
      sourceX: part.baseX,
      sourceY: part.baseY,
      sourceWidth: part.width,
      sourceHeight: part.height,
      targetX: _toCanvas(part.targetX),
      targetY: _toCanvas(part.targetY),
      targetWidth: part.width * personTextureBaseScale,
      targetHeight: part.height * personTextureBaseScale,
    );
  }
  if (isLegacy && _isSolidBlackHeadOverlay(normalized)) return canvas;

  for (final part in parts) {
    final inflation = personTextureBaseScale ~/ part.overlayInflationDivisor;
    _compositeScaled(
      source: normalized,
      target: canvas,
      sourceX: part.overlayX,
      sourceY: part.overlayY,
      sourceWidth: part.width,
      sourceHeight: part.height,
      targetX: _toCanvas(part.targetX) - inflation,
      targetY: _toCanvas(part.targetY) - inflation,
      targetWidth: part.width * personTextureBaseScale + 2 * inflation,
      targetHeight: part.height * personTextureBaseScale + 2 * inflation,
    );
  }

  return canvas;
}

// Legacy skins only store the right limbs; the left ones are mirrored copies.
img.Image _upgradeLegacySheet(img.Image legacy) {
  final upgraded = img.Image(
    width: legacy.width,
    height: minPersonSpriteSheetSize,
    numChannels: _rgbaChannelCount,
  );
  img.compositeImage(upgraded, legacy);
  _copyMirrored(upgraded, fromX: 4, fromY: 20, toX: 20, toY: 52);
  _copyMirrored(upgraded, fromX: 44, fromY: 20, toX: 36, toY: 52);
  return upgraded;
}

void _copyMirrored(
  img.Image image, {
  required int fromX,
  required int fromY,
  required int toX,
  required int toY,
}) {
  for (var y = 0; y < _limbHeight; y++) {
    for (var x = 0; x < _wideArmWidth; x++) {
      final pixel = image.getPixel(fromX + _wideArmWidth - 1 - x, fromY + y);
      image.setPixel(toX + x, toY + y, pixel);
    }
  }
}

int _toCanvas(int skinPixels) =>
    personTexturePadding + skinPixels * personTextureBaseScale;

// Stretches the source region over the target region by nearest neighbor.
void _compositeScaled({
  required img.Image source,
  required img.Image target,
  required int sourceX,
  required int sourceY,
  required int sourceWidth,
  required int sourceHeight,
  required int targetX,
  required int targetY,
  required int targetWidth,
  required int targetHeight,
}) {
  for (var y = 0; y < targetHeight; y++) {
    for (var x = 0; x < targetWidth; x++) {
      final src = source.getPixel(
        sourceX + x * sourceWidth ~/ targetWidth,
        sourceY + y * sourceHeight ~/ targetHeight,
      );
      final srcA = src.a.toInt();
      if (srcA == 0) continue;

      final dstX = targetX + x;
      final dstY = targetY + y;
      if (srcA == _maxChannelValue) {
        target.setPixelRgba(dstX, dstY, src.r, src.g, src.b, srcA);
        continue;
      }

      final dst = target.getPixel(dstX, dstY);
      final dstA = dst.a.toInt();
      if (dstA == 0) {
        target.setPixelRgba(dstX, dstY, src.r, src.g, src.b, srcA);
        continue;
      }

      final srcAlpha = srcA / _maxChannelValue;
      final dstAlpha = dstA / _maxChannelValue;
      final inverseSrcAlpha = 1.0 - srcAlpha;
      final outAlpha = srcAlpha + dstAlpha * inverseSrcAlpha;
      final outR =
          ((src.r * srcAlpha + dst.r * dstAlpha * inverseSrcAlpha) / outAlpha)
              .round();
      final outG =
          ((src.g * srcAlpha + dst.g * dstAlpha * inverseSrcAlpha) / outAlpha)
              .round();
      final outB =
          ((src.b * srcAlpha + dst.b * dstAlpha * inverseSrcAlpha) / outAlpha)
              .round();
      final outA = (outAlpha * _maxChannelValue).round();
      target.setPixelRgba(dstX, dstY, outR, outG, outB, outA);
    }
  }
}

SkinModel _detectSkinModel(img.Image spriteSheet) {
  for (final region in _wideOnlyArmBackRegions) {
    for (var y = region.y; y < region.y + region.height; y++) {
      for (var x = region.x; x < region.x + region.width; x++) {
        if (spriteSheet.getPixel(x, y).a > 0) {
          return SkinModel.wide;
        }
      }
    }
  }
  return SkinModel.slim;
}

// Legacy skins saved without transparency fill unused head overlays with
// opaque black.
bool _isSolidBlackHeadOverlay(img.Image spriteSheet) {
  for (
    var y = _headPart.overlayY;
    y < _headPart.overlayY + _headPart.height;
    y++
  ) {
    for (
      var x = _headPart.overlayX;
      x < _headPart.overlayX + _headPart.width;
      x++
    ) {
      final pixel = spriteSheet.getPixel(x, y);
      if (pixel.r != 0 ||
          pixel.g != 0 ||
          pixel.b != 0 ||
          pixel.a != _maxChannelValue) {
        return false;
      }
    }
  }
  return true;
}
