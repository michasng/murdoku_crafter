import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../tool/build_object_texture.dart';

img.Image _solidTexture(
  int width,
  int height, {
  required int red,
  required int green,
  required int blue,
  int alpha = 255,
}) {
  final image = img.Image(width: width, height: height, numChannels: 4);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      image.setPixelRgba(x, y, red, green, blue, alpha);
    }
  }
  return image;
}

List<int> _rgbaAt(img.Image image, int x, int y) {
  final pixel = image.getPixel(x, y);
  return [pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt(), pixel.a.toInt()];
}

void main() {
  group('buildObjectTexture', () {
    test('when given 16x16 top and front textures with defaults, then it '
        'produces a centered 64x64 block with a darkened front and a full '
        '4-side inside outline', () {
      final top = _solidTexture(16, 16, red: 200, green: 100, blue: 50);
      final front = _solidTexture(16, 16, red: 100, green: 200, blue: 50);

      final result = buildObjectTexture(topTexture: top, frontTexture: front);

      expect(result.width, 64);
      expect(result.height, 64);
      // Outside the centered 48px-wide block is transparent.
      expect(_rgbaAt(result, 7, 10), [0, 0, 0, 0]);
      expect(_rgbaAt(result, 56, 10), [0, 0, 0, 0]);
      // Inside outline covers all four edges.
      expect(_rgbaAt(result, 8, 0), [0, 0, 0, 255]);
      expect(_rgbaAt(result, 30, 0), [0, 0, 0, 255]);
      expect(_rgbaAt(result, 8, 30), [0, 0, 0, 255]);
      expect(_rgbaAt(result, 55, 30), [0, 0, 0, 255]);
      expect(_rgbaAt(result, 8, 63), [0, 0, 0, 255]);
      expect(_rgbaAt(result, 20, 63), [0, 0, 0, 255]);
      expect(_rgbaAt(result, 55, 63), [0, 0, 0, 255]);
      // Top interior keeps original color.
      expect(_rgbaAt(result, 20, 20), [200, 100, 50, 255]);
      // Front interior is darkened by 40% black overlay (60% retained).
      expect(_rgbaAt(result, 20, 55), [60, 120, 30, 255]);
    });

    test('when front texture is omitted and top is rotated clockwise, then '
        'only the rotated top and its outline are drawn without a front or '
        'shadow', () {
      final top = _solidTexture(4, 4, red: 10, green: 20, blue: 30);
      // Mark top-left pixel of source as bright red.
      top.setPixelRgba(0, 0, 200, 0, 0, 255);

      final result = buildObjectTexture(
        topTexture: top,
        clockwiseRotations: 1,
        outlinePlacement: OutlinePlacement.outside,
        verticalAlignment: VerticalAlignment.top,
        horizontalAlignment: HorizontalAlignment.left,
      );

      // 4x4 top scaled 3x -> 12x12 at (0,0)..(11,11).
      // Rotating 90° clockwise moves top-left (0,0) to top-right (9..11, 0..2).
      expect(_rgbaAt(result, 10, 1), [200, 0, 0, 255]);
      expect(_rgbaAt(result, 1, 1), [10, 20, 30, 255]);
      // Outside outline sits on y=12; no front exists at y=13.
      expect(_rgbaAt(result, 1, 12), [0, 0, 0, 255]);
      expect(_rgbaAt(result, 1, 13), [0, 0, 0, 0]);
    });

    test('when the front texture has transparent rows at the top, then the '
        'front sits flush below the top with no gap', () {
      final top = _solidTexture(16, 16, red: 200, green: 0, blue: 0);
      final front = _solidTexture(16, 16, red: 0, green: 0, blue: 0, alpha: 0);
      // Only the bottom 9 rows (y=7..15) are opaque, like a bed side texture.
      for (var y = 7; y < 16; y++) {
        for (var x = 0; x < 16; x++) {
          front.setPixelRgba(x, y, 0, 100, 200, 255);
        }
      }

      final result = buildObjectTexture(
        topTexture: top,
        frontTexture: front,
        outlinePlacement: OutlinePlacement.inside,
        skippedOutlineSides: const {OutlineSide.bottom},
        verticalAlignment: VerticalAlignment.bottom,
        horizontalAlignment: HorizontalAlignment.right,
      );

      // Combined height is 48 + 9 = 57, bottom-aligned at y=7..63 (x=16..63).
      expect(_rgbaAt(result, 30, 6), [0, 0, 0, 0]);
      expect(_rgbaAt(result, 30, 7), [0, 0, 0, 255]); // Top outline.
      expect(_rgbaAt(result, 30, 54), [200, 0, 0, 255]); // Last row of top.
      // First row of front sits immediately at y=55 with no gap.
      expect(_rgbaAt(result, 30, 55), [0, 60, 120, 255]);
      expect(_rgbaAt(result, 30, 63), [0, 60, 120, 255]);
    });

    test('when multiple outline sides are skipped, then only the remaining '
        'sides are outlined for both inside and outside placements', () {
      final top = _solidTexture(4, 4, red: 120, green: 120, blue: 120);
      const skipped = {OutlineSide.left, OutlineSide.bottom};

      final insideResult = buildObjectTexture(
        topTexture: top,
        outlinePlacement: OutlinePlacement.inside,
        skippedOutlineSides: skipped,
      );
      final outsideResult = buildObjectTexture(
        topTexture: top,
        outlinePlacement: OutlinePlacement.outside,
        skippedOutlineSides: skipped,
      );

      // 12x12 top centered at x=26..37, y=26..37.
      // Inside: top and right are outlined; left, bottom, and bottom-left are not.
      expect(_rgbaAt(insideResult, 31, 26), [0, 0, 0, 255]);
      expect(_rgbaAt(insideResult, 37, 31), [0, 0, 0, 255]);
      expect(_rgbaAt(insideResult, 26, 26), [
        0,
        0,
        0,
        255,
      ]); // Top-left via top.
      expect(_rgbaAt(insideResult, 37, 37), [
        0,
        0,
        0,
        255,
      ]); // Bottom-right via right.
      expect(_rgbaAt(insideResult, 26, 31), [120, 120, 120, 255]);
      expect(_rgbaAt(insideResult, 31, 37), [120, 120, 120, 255]);
      expect(_rgbaAt(insideResult, 26, 37), [120, 120, 120, 255]);

      // Outside: top (y=25) and right (x=38) are outlined; left (x=25) and bottom (y=38) are not.
      expect(_rgbaAt(outsideResult, 31, 25), [0, 0, 0, 255]);
      expect(_rgbaAt(outsideResult, 38, 31), [0, 0, 0, 255]);
      expect(_rgbaAt(outsideResult, 38, 25), [0, 0, 0, 255]);
      expect(_rgbaAt(outsideResult, 25, 31), [0, 0, 0, 0]);
      expect(_rgbaAt(outsideResult, 31, 38), [0, 0, 0, 0]);
      expect(_rgbaAt(outsideResult, 25, 25), [0, 0, 0, 0]);
      expect(_rgbaAt(outsideResult, 38, 38), [0, 0, 0, 0]);
    });

    test('when the front texture has transparent pixels, then those pixels '
        'stay transparent instead of receiving the shadow overlay', () {
      final top = _solidTexture(4, 4, red: 100, green: 100, blue: 100);
      final front = _solidTexture(4, 4, red: 100, green: 100, blue: 100);
      // Leave the bottom-middle pixels transparent.
      front.setPixelRgba(1, 3, 0, 0, 0, 0);
      front.setPixelRgba(2, 3, 0, 0, 0, 0);

      final result = buildObjectTexture(
        topTexture: top,
        frontTexture: front,
        outlinePlacement: OutlinePlacement.inside,
        verticalAlignment: VerticalAlignment.top,
        horizontalAlignment: HorizontalAlignment.left,
      );

      // Front row 3 is at y=15, columns 1..2 scaled 3x are x=3..8.
      expect(_rgbaAt(result, 5, 15), [0, 0, 0, 0]);
    });

    test('when using inside outline with bottom skipped on a smaller centered '
        'texture, then diagonal neighbors trigger the outline and the lowest '
        'non-transparent row omits its bottom edge', () {
      final top = _solidTexture(4, 4, red: 120, green: 120, blue: 120);
      final front = _solidTexture(4, 4, red: 120, green: 120, blue: 120);
      // Carve a transparent notch at (0, 0) of the top texture.
      top.setPixelRgba(0, 0, 0, 0, 0, 0);

      final result = buildObjectTexture(
        topTexture: top,
        frontTexture: front,
        outlinePlacement: OutlinePlacement.inside,
        skippedOutlineSides: const {OutlineSide.bottom},
      );

      // Combined size is 12x16, centered at x=26..37, y=24..39 (bottomRow=39).
      // Notch occupies x=26..28, y=24..26. Pixel (29, 27) touches (28, 26)
      // only diagonally, so 8-way neighbors outline it.
      expect(_rgbaAt(result, 29, 27), [0, 0, 0, 255]);
      // Bottom row y=39 omits bottom-edge outline on interior pixels.
      expect(_rgbaAt(result, 31, 39), [72, 72, 72, 255]);
      // Left and right edges on bottom row y=39 remain outlined.
      expect(_rgbaAt(result, 26, 39), [0, 0, 0, 255]);
      expect(_rgbaAt(result, 37, 39), [0, 0, 0, 255]);
    });

    test('when using outside outline on a centered texture, then 8-way '
        'adjacent pixels including all four diagonal corners are outlined', () {
      final top = _solidTexture(4, 4, red: 120, green: 120, blue: 120);
      final front = _solidTexture(4, 4, red: 120, green: 120, blue: 120);

      final result = buildObjectTexture(
        topTexture: top,
        frontTexture: front,
        outlinePlacement: OutlinePlacement.outside,
      );

      // Object occupies x=26..37, y=24..39.
      // All four diagonal corners are outlined by 8-way adjacency.
      expect(_rgbaAt(result, 25, 23), [0, 0, 0, 255]);
      expect(_rgbaAt(result, 38, 23), [0, 0, 0, 255]);
      expect(_rgbaAt(result, 25, 40), [0, 0, 0, 255]);
      expect(_rgbaAt(result, 38, 40), [0, 0, 0, 255]);
      expect(_rgbaAt(result, 30, 40), [0, 0, 0, 255]);
      // Original object edge pixels remain un-overwritten.
      expect(_rgbaAt(result, 26, 24), [120, 120, 120, 255]);
    });

    test('when aligned to bottom-right, then the texture sits flush against '
        'the bottom and right edges of the 64x64 canvas', () {
      final top = _solidTexture(4, 4, red: 100, green: 50, blue: 25);
      final front = _solidTexture(4, 4, red: 100, green: 50, blue: 25);

      final result = buildObjectTexture(
        topTexture: top,
        frontTexture: front,
        outlinePlacement: OutlinePlacement.outside,
        verticalAlignment: VerticalAlignment.bottom,
        horizontalAlignment: HorizontalAlignment.right,
      );

      // 12x16 object at x=52..63, y=48..63.
      expect(_rgbaAt(result, 52, 48), [100, 50, 25, 255]);
      expect(_rgbaAt(result, 63, 63), [60, 30, 15, 255]);
      // Outside outline sits on x=51 and y=47.
      expect(_rgbaAt(result, 51, 47), [0, 0, 0, 255]);
      expect(_rgbaAt(result, 51, 63), [0, 0, 0, 255]);
    });

    test('when an input texture uses a 4-bit indexed palette without alpha, '
        'then its colors are expanded to full 8-bit opaque RGBA', () {
      final top = _solidTexture(4, 4, red: 100, green: 100, blue: 100);
      final palettedFront = img.Image(
        width: 4,
        height: 4,
        format: img.Format.uint4,
        numChannels: 3,
        withPalette: true,
      );
      palettedFront.palette?.setRgb(0, 100, 200, 50);
      for (var y = 0; y < 4; y++) {
        for (var x = 0; x < 4; x++) {
          palettedFront.setPixelIndex(x, y, 0);
        }
      }

      final result = buildObjectTexture(
        topTexture: top,
        frontTexture: palettedFront,
        outlinePlacement: OutlinePlacement.outside,
        verticalAlignment: VerticalAlignment.top,
        horizontalAlignment: HorizontalAlignment.left,
      );

      // Front sits at y=12..15, darkened to 60% of (100, 200, 50) with alpha 255.
      expect(_rgbaAt(result, 2, 13), [60, 120, 30, 255]);
    });

    test('when a custom scale is provided, then top is scaled in both '
        'dimensions and front width is scaled while front height stays 1x', () {
      final top = _solidTexture(4, 4, red: 100, green: 50, blue: 25);
      final front = _solidTexture(4, 4, red: 100, green: 200, blue: 50);

      final result = buildObjectTexture(
        topTexture: top,
        frontTexture: front,
        scale: 4,
        outlinePlacement: OutlinePlacement.outside,
        verticalAlignment: VerticalAlignment.top,
        horizontalAlignment: HorizontalAlignment.left,
      );

      // 4x4 top scaled 4x -> 16x16 at x=0..15, y=0..15.
      expect(_rgbaAt(result, 15, 15), [100, 50, 25, 255]);
      // 4x4 front scaled 4x wide, 1x tall -> 16x4 at x=0..15, y=16..19.
      expect(_rgbaAt(result, 15, 16), [60, 120, 30, 255]);
      expect(_rgbaAt(result, 15, 19), [60, 120, 30, 255]);
      // Outside outline sits on x=16 and y=20.
      expect(_rgbaAt(result, 16, 15), [0, 0, 0, 255]);
      expect(_rgbaAt(result, 15, 20), [0, 0, 0, 255]);
      expect(_rgbaAt(result, 17, 15), [0, 0, 0, 0]);
    });

    test('when scale is not positive, then an ArgumentError is thrown', () {
      final valid = _solidTexture(4, 4, red: 255, green: 255, blue: 255);

      expect(
        () => buildObjectTexture(topTexture: valid, scale: 0),
        throwsArgumentError,
      );
      expect(
        () => buildObjectTexture(topTexture: valid, scale: -1),
        throwsArgumentError,
      );
    });

    test('when an input texture exceeds 16x16, then an ArgumentError is '
        'thrown', () {
      final oversized = _solidTexture(17, 16, red: 255, green: 255, blue: 255);
      final valid = _solidTexture(16, 16, red: 255, green: 255, blue: 255);

      expect(
        () => buildObjectTexture(topTexture: oversized, frontTexture: valid),
        throwsArgumentError,
      );
      expect(
        () => buildObjectTexture(topTexture: valid, frontTexture: oversized),
        throwsArgumentError,
      );
    });
  });
}
