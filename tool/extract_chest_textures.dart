import 'package:image/image.dart' as img;

enum ChestSize { single, large }

// Source sheets place the front half on the opposite side from the top half.
enum ChestSide { left, right }

final class ChestTextures {
  const ChestTextures({required this.top, required this.front});

  final img.Image top;

  final img.Image front;
}

const minChestSpriteSheetSize = 64;

const chestOutputTextureSize = 16;

const _rgbaChannelCount = 4;
const _rotationDegrees = 180;
const _bottomAlignedYOffset = 2;
const _lockYInFront = 3;

typedef _CutoutRect = ({int x, int y, int width, int height});

typedef _ChestLayout = ({
  _CutoutRect top,
  _CutoutRect body,
  _CutoutRect lid,
  _CutoutRect lock,
});

const _singleLayout = (
  top: (x: 22, y: 50, width: 14, height: 14),
  body: (x: 8, y: 21, width: 14, height: 10),
  lid: (x: 8, y: 45, width: 14, height: 4),
  lock: (x: 58, y: 59, width: 2, height: 4),
);

const _largeLayout = (
  top: (x: 20, y: 50, width: 15, height: 14),
  body: (x: 6, y: 21, width: 15, height: 10),
  lid: (x: 6, y: 45, width: 15, height: 4),
  lock: (x: 60, y: 59, width: 1, height: 4),
);

ChestTextures extractChestTextures(
  img.Image spriteSheet, {
  ChestSize size = ChestSize.single,
  ChestSide? side,
}) {
  if (spriteSheet.width < minChestSpriteSheetSize ||
      spriteSheet.height < minChestSpriteSheetSize) {
    throw ArgumentError(
      'Chest sprite sheet must be at least '
      '${minChestSpriteSheetSize}x$minChestSpriteSheetSize pixels '
      '(got ${spriteSheet.width}x${spriteSheet.height}).',
    );
  }
  if (size == ChestSize.large && side == null) {
    throw ArgumentError('side is required when size is ChestSize.large.');
  }
  if (size == ChestSize.single && side != null) {
    throw ArgumentError('side is not allowed when size is ChestSize.single.');
  }

  final rotated = img.copyRotate(
    spriteSheet.convert(
      format: img.Format.uint8,
      numChannels: _rgbaChannelCount,
    ),
    angle: _rotationDegrees,
  );

  final _ChestLayout layout = switch (size) {
    ChestSize.single => _singleLayout,
    ChestSize.large => _largeLayout,
  };
  final topTargetX = switch (side) {
    null => (chestOutputTextureSize - layout.top.width) ~/ 2,
    ChestSide.left => chestOutputTextureSize - layout.top.width,
    ChestSide.right => 0,
  };
  final frontTargetX = switch (side) {
    null => (chestOutputTextureSize - layout.lid.width) ~/ 2,
    ChestSide.left => 0,
    ChestSide.right => chestOutputTextureSize - layout.lid.width,
  };
  final lockXInFront = switch (side) {
    null => (layout.lid.width - layout.lock.width) ~/ 2,
    ChestSide.left => 0,
    ChestSide.right => layout.lid.width - layout.lock.width,
  };

  final topOutput = _newOutputCanvas();
  _copyRegion(
    source: rotated,
    target: topOutput,
    sourceX: layout.top.x,
    sourceY: layout.top.y,
    width: layout.top.width,
    height: layout.top.height,
    targetX: topTargetX,
    targetY: _bottomAlignedYOffset,
  );

  final frontOutput = _newOutputCanvas();
  _copyRegion(
    source: rotated,
    target: frontOutput,
    sourceX: layout.lid.x,
    sourceY: layout.lid.y,
    width: layout.lid.width,
    height: layout.lid.height,
    targetX: frontTargetX,
    targetY: _bottomAlignedYOffset,
  );
  _copyRegion(
    source: rotated,
    target: frontOutput,
    sourceX: layout.body.x,
    sourceY: layout.body.y,
    width: layout.body.width,
    height: layout.body.height,
    targetX: frontTargetX,
    targetY: _bottomAlignedYOffset + layout.lid.height,
  );
  _copyRegion(
    source: rotated,
    target: frontOutput,
    sourceX: layout.lock.x,
    sourceY: layout.lock.y,
    width: layout.lock.width,
    height: layout.lock.height,
    targetX: frontTargetX + lockXInFront,
    targetY: _bottomAlignedYOffset + _lockYInFront,
  );

  return ChestTextures(top: topOutput, front: frontOutput);
}

img.Image _newOutputCanvas() => img.Image(
  width: chestOutputTextureSize,
  height: chestOutputTextureSize,
  numChannels: _rgbaChannelCount,
);

void _copyRegion({
  required img.Image source,
  required img.Image target,
  required int sourceX,
  required int sourceY,
  required int width,
  required int height,
  required int targetX,
  required int targetY,
}) {
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final pixel = source.getPixel(sourceX + x, sourceY + y);
      target.setPixelRgba(
        targetX + x,
        targetY + y,
        pixel.r,
        pixel.g,
        pixel.b,
        pixel.a,
      );
    }
  }
}
