import 'dart:math';

import 'package:image/image.dart' as img;

/// Where the 1-pixel black outline is drawn relative to the object's pixels.
enum OutlinePlacement {
  /// Replaces the outermost opaque pixels of the object.
  inside,

  /// Draws into transparent pixels adjacent to the object.
  outside,
}

/// Sides of the object's bounding box whose 1-pixel outline can be skipped.
enum OutlineSide {
  /// The top edge of the object's opaque bounding box.
  top,

  /// The right edge of the object's opaque bounding box.
  right,

  /// The bottom edge of the object's opaque bounding box.
  bottom,

  /// The left edge of the object's opaque bounding box.
  left,
}

/// Vertical alignment of the constructed object inside the 64x64 output.
enum VerticalAlignment {
  /// Aligns the object to the top edge of the output canvas.
  top,

  /// Centers the object vertically inside the output canvas.
  center,

  /// Aligns the object to the bottom edge of the output canvas.
  bottom,
}

/// Horizontal alignment of the constructed object inside the 64x64 output.
enum HorizontalAlignment {
  /// Aligns the object to the left edge of the output canvas.
  left,

  /// Centers the object horizontally inside the output canvas.
  center,

  /// Aligns the object to the right edge of the output canvas.
  right,
}

/// The maximum width and height of an input texture, in pixels.
const maxObjectSourceTextureSize = 16;

/// The width and height of the generated object texture, in pixels.
const objectOutputTextureSize = 64;

/// The default nearest-neighbor scale factor applied to object textures.
const defaultObjectTextureScale = 3;

const _rgbaChannelCount = 4;
const _frontHeightScaleFactor = 1;
const _quarterTurnsPerFullRotation = 4;
const _degreesPerQuarterTurn = 90;
const _frontShadowRetention = 0.6;
const _opaqueAlpha = 255;

/// Constructs a 64x64 2.5D object texture from [topTexture] and an optional
/// [frontTexture].
///
/// Inputs must be at most 16x16 pixels. [topTexture] is scaled by [scale] in
/// both dimensions with nearest-neighbor sampling and rotated clockwise by
/// [clockwiseRotations] quarter-turns. When [frontTexture] is provided, it is
/// scaled by [scale] in width only, darkened with a 40% black overlay on
/// non-transparent pixels, and placed directly below the top texture without
/// any transparent vertical gap. A 1-pixel solid black outline (8-way
/// neighbors) is then applied according to [outlinePlacement], omitting any
/// outer edges listed in [skippedOutlineSides].
img.Image buildObjectTexture({
  required img.Image topTexture,
  img.Image? frontTexture,
  int scale = defaultObjectTextureScale,
  int clockwiseRotations = 0,
  OutlinePlacement outlinePlacement = OutlinePlacement.inside,
  Set<OutlineSide> skippedOutlineSides = const {},
  VerticalAlignment verticalAlignment = VerticalAlignment.center,
  HorizontalAlignment horizontalAlignment = HorizontalAlignment.center,
}) {
  if (scale <= 0) {
    throw ArgumentError('scale must be a positive integer (got $scale).');
  }

  final normalizedTop = _normalizeSourceTexture(topTexture, 'topTexture');
  final scaledTop = _trimVerticalTransparency(
    _rotateClockwise(
      _scaleNearest(normalizedTop, scaleX: scale, scaleY: scale),
      clockwiseRotations,
    ),
  );

  final darkenedFront = frontTexture == null
      ? null
      : _trimVerticalTransparency(
          _darkenNonTransparentPixels(
            _scaleNearest(
              _normalizeSourceTexture(frontTexture, 'frontTexture'),
              scaleX: scale,
              scaleY: _frontHeightScaleFactor,
            ),
          ),
        );

  final canvas = img.Image(
    width: objectOutputTextureSize,
    height: objectOutputTextureSize,
    numChannels: _rgbaChannelCount,
  );

  final topHeight = scaledTop?.height ?? 0;
  final frontHeight = darkenedFront?.height ?? 0;
  final combinedHeight = topHeight + frontHeight;
  final topY = _alignedOffset(
    objectOutputTextureSize,
    combinedHeight,
    verticalAlignment,
  );

  if (scaledTop != null) {
    final topX = _alignedOffset(
      objectOutputTextureSize,
      scaledTop.width,
      horizontalAlignment,
    );
    _blit(canvas, scaledTop, offsetX: topX, offsetY: topY);
  }

  if (darkenedFront != null) {
    final frontX = _alignedOffset(
      objectOutputTextureSize,
      darkenedFront.width,
      horizontalAlignment,
    );
    _blit(canvas, darkenedFront, offsetX: frontX, offsetY: topY + topHeight);
  }

  _applyOutline(canvas, outlinePlacement, skippedSides: skippedOutlineSides);
  return canvas;
}

img.Image _normalizeSourceTexture(img.Image source, String name) {
  if (source.width <= 0 ||
      source.height <= 0 ||
      source.width > maxObjectSourceTextureSize ||
      source.height > maxObjectSourceTextureSize) {
    throw ArgumentError(
      '$name must be at most '
      '${maxObjectSourceTextureSize}x$maxObjectSourceTextureSize pixels '
      '(got ${source.width}x${source.height}).',
    );
  }
  return source.convert(
    format: img.Format.uint8,
    numChannels: _rgbaChannelCount,
  );
}

img.Image _scaleNearest(
  img.Image source, {
  required int scaleX,
  required int scaleY,
}) {
  final result = img.Image(
    width: source.width * scaleX,
    height: source.height * scaleY,
    numChannels: _rgbaChannelCount,
  );
  for (var y = 0; y < source.height; y++) {
    for (var x = 0; x < source.width; x++) {
      final pixel = source.getPixel(x, y);
      for (var dy = 0; dy < scaleY; dy++) {
        for (var dx = 0; dx < scaleX; dx++) {
          result.setPixelRgba(
            x * scaleX + dx,
            y * scaleY + dy,
            pixel.r,
            pixel.g,
            pixel.b,
            pixel.a,
          );
        }
      }
    }
  }
  return result;
}

img.Image _rotateClockwise(img.Image source, int clockwiseRotations) {
  final turns =
      ((clockwiseRotations % _quarterTurnsPerFullRotation) +
          _quarterTurnsPerFullRotation) %
      _quarterTurnsPerFullRotation;
  if (turns == 0) return source;
  return img.copyRotate(source, angle: turns * _degreesPerQuarterTurn);
}

img.Image _darkenNonTransparentPixels(img.Image source) {
  final result = img.Image(
    width: source.width,
    height: source.height,
    numChannels: _rgbaChannelCount,
  );
  for (var y = 0; y < source.height; y++) {
    for (var x = 0; x < source.width; x++) {
      final pixel = source.getPixel(x, y);
      if (pixel.a == 0) continue;
      result.setPixelRgba(
        x,
        y,
        (pixel.r * _frontShadowRetention).round(),
        (pixel.g * _frontShadowRetention).round(),
        (pixel.b * _frontShadowRetention).round(),
        pixel.a,
      );
    }
  }
  return result;
}

int _alignedOffset(int canvasSize, int contentSize, Enum alignment) {
  final remaining = max(0, canvasSize - contentSize);
  return switch (alignment) {
    VerticalAlignment.top || HorizontalAlignment.left => 0,
    VerticalAlignment.center || HorizontalAlignment.center => remaining ~/ 2,
    VerticalAlignment.bottom || HorizontalAlignment.right => remaining,
    _ => 0,
  };
}

void _blit(
  img.Image target,
  img.Image source, {
  required int offsetX,
  required int offsetY,
}) {
  for (var y = 0; y < source.height; y++) {
    final targetY = offsetY + y;
    if (targetY < 0 || targetY >= target.height) continue;
    for (var x = 0; x < source.width; x++) {
      final targetX = offsetX + x;
      if (targetX < 0 || targetX >= target.width) continue;
      final pixel = source.getPixel(x, y);
      target.setPixelRgba(targetX, targetY, pixel.r, pixel.g, pixel.b, pixel.a);
    }
  }
}

img.Image? _trimVerticalTransparency(img.Image source) {
  int? firstOpaqueRow;
  int? lastOpaqueRow;
  for (var y = 0; y < source.height; y++) {
    for (var x = 0; x < source.width; x++) {
      if (source.getPixel(x, y).a > 0) {
        firstOpaqueRow ??= y;
        lastOpaqueRow = y;
        break;
      }
    }
  }
  if (firstOpaqueRow == null || lastOpaqueRow == null) return null;
  if (firstOpaqueRow == 0 && lastOpaqueRow == source.height - 1) return source;
  return img.copyCrop(
    source,
    x: 0,
    y: firstOpaqueRow,
    width: source.width,
    height: lastOpaqueRow - firstOpaqueRow + 1,
  );
}

void _applyOutline(
  img.Image canvas,
  OutlinePlacement placement, {
  required Set<OutlineSide> skippedSides,
}) {
  final opaqueMask = List.generate(
    canvas.height,
    (y) => List.generate(canvas.width, (x) => canvas.getPixel(x, y).a > 0),
  );
  final bounds = _findOpaqueBounds(opaqueMask);
  if (bounds == null) return;

  final minX = skippedSides.contains(OutlineSide.left) ? bounds.minX : 0;
  final maxX = skippedSides.contains(OutlineSide.right)
      ? bounds.maxX
      : canvas.width - 1;
  final minY = skippedSides.contains(OutlineSide.top) ? bounds.minY : 0;
  final maxY = skippedSides.contains(OutlineSide.bottom)
      ? bounds.maxY
      : canvas.height - 1;

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final shouldOutline = switch (placement) {
        OutlinePlacement.inside =>
          opaqueMask[y][x] &&
              _hasTransparentNeighbor(
                opaqueMask,
                x,
                y,
                bounds: bounds,
                skippedSides: skippedSides,
              ),
        OutlinePlacement.outside =>
          !opaqueMask[y][x] && _hasOpaqueNeighbor(opaqueMask, x, y),
      };
      if (shouldOutline) {
        canvas.setPixelRgba(x, y, 0, 0, 0, _opaqueAlpha);
      }
    }
  }
}

({int minX, int maxX, int minY, int maxY})? _findOpaqueBounds(
  List<List<bool>> opaqueMask,
) {
  int? minX;
  int? maxX;
  int? minY;
  int? maxY;
  for (var y = 0; y < opaqueMask.length; y++) {
    final row = opaqueMask[y];
    for (var x = 0; x < row.length; x++) {
      if (!row[x]) continue;
      minX = minX == null ? x : min(minX, x);
      maxX = maxX == null ? x : max(maxX, x);
      minY ??= y;
      maxY = y;
    }
  }
  if (minX == null || maxX == null || minY == null || maxY == null) {
    return null;
  }
  return (minX: minX, maxX: maxX, minY: minY, maxY: maxY);
}

bool _hasTransparentNeighbor(
  List<List<bool>> opaqueMask,
  int x,
  int y, {
  required ({int minX, int maxX, int minY, int maxY}) bounds,
  required Set<OutlineSide> skippedSides,
}) {
  final height = opaqueMask.length;
  final width = opaqueMask.first.length;
  for (var dy = -1; dy <= 1; dy++) {
    final ny = y + dy;
    if (skippedSides.contains(OutlineSide.top) && ny < bounds.minY) continue;
    if (skippedSides.contains(OutlineSide.bottom) && ny > bounds.maxY) continue;
    for (var dx = -1; dx <= 1; dx++) {
      if (dx == 0 && dy == 0) continue;
      final nx = x + dx;
      if (skippedSides.contains(OutlineSide.left) && nx < bounds.minX) continue;
      if (skippedSides.contains(OutlineSide.right) && nx > bounds.maxX) {
        continue;
      }
      if (nx < 0 ||
          nx >= width ||
          ny < 0 ||
          ny >= height ||
          !opaqueMask[ny][nx]) {
        return true;
      }
    }
  }
  return false;
}

bool _hasOpaqueNeighbor(List<List<bool>> opaqueMask, int x, int y) {
  final height = opaqueMask.length;
  final width = opaqueMask.first.length;
  for (var dy = -1; dy <= 1; dy++) {
    final ny = y + dy;
    if (ny < 0 || ny >= height) continue;
    for (var dx = -1; dx <= 1; dx++) {
      if (dx == 0 && dy == 0) continue;
      final nx = x + dx;
      if (nx < 0 || nx >= width) continue;
      if (opaqueMask[ny][nx]) return true;
    }
  }
  return false;
}
