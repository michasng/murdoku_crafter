import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../tool/extract_chest_textures.dart';

/// Paints a solid rectangle on the *rotated* 64x64 sprite sheet by writing to
/// the corresponding unrotated coordinates `(63 - x, 63 - y)`.
void _paintRotatedRect(
  img.Image unrotatedSheet, {
  required int minX,
  required int minY,
  required int maxX,
  required int maxY,
  required int red,
  required int green,
  required int blue,
}) {
  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      unrotatedSheet.setPixelRgba(63 - x, 63 - y, red, green, blue, 255);
    }
  }
}

List<int> _rgbaAt(img.Image image, int x, int y) {
  final pixel = image.getPixel(x, y);
  return [pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt(), pixel.a.toInt()];
}

void main() {
  group('extractChestTextures', () {
    test('when given a 64x64 chest sprite sheet, then it rotates 180 degrees '
        'and extracts bottom-aligned, horizontally centered 16x16 top and '
        'front textures', () {
      final sheet = img.Image(width: 64, height: 64, numChannels: 4);
      _paintRotatedRect(
        sheet,
        minX: 22,
        minY: 50,
        maxX: 35,
        maxY: 63,
        red: 200,
        green: 100,
        blue: 50,
      );
      _paintRotatedRect(
        sheet,
        minX: 8,
        minY: 45,
        maxX: 21,
        maxY: 48,
        red: 10,
        green: 200,
        blue: 20,
      );
      _paintRotatedRect(
        sheet,
        minX: 8,
        minY: 21,
        maxX: 21,
        maxY: 30,
        red: 30,
        green: 40,
        blue: 200,
      );
      _paintRotatedRect(
        sheet,
        minX: 58,
        minY: 59,
        maxX: 59,
        maxY: 62,
        red: 220,
        green: 220,
        blue: 220,
      );
      // Mark one specific pixel in the top cutout to verify orientation after 180° rotation.
      sheet.setPixelRgba(63 - 22, 63 - 50, 255, 0, 0, 255);

      final textures = extractChestTextures(sheet);

      expect(textures.top.width, 16);
      expect(textures.top.height, 16);
      expect(textures.front.width, 16);
      expect(textures.front.height, 16);

      // Top margins (y=0..1, x=0, x=15) are transparent; content sits at (1..14, 2..15).
      expect(_rgbaAt(textures.top, 0, 2), [0, 0, 0, 0]);
      expect(_rgbaAt(textures.top, 15, 2), [0, 0, 0, 0]);
      expect(_rgbaAt(textures.top, 5, 1), [0, 0, 0, 0]);
      expect(_rgbaAt(textures.top, 1, 2), [255, 0, 0, 255]);
      expect(_rgbaAt(textures.top, 14, 15), [200, 100, 50, 255]);

      // Front margins are transparent; lid at y=2..5, body at y=6..15, lock at (7..8, 5..8).
      expect(_rgbaAt(textures.front, 0, 6), [0, 0, 0, 0]);
      expect(_rgbaAt(textures.front, 5, 1), [0, 0, 0, 0]);
      expect(_rgbaAt(textures.front, 1, 2), [10, 200, 20, 255]);
      expect(_rgbaAt(textures.front, 14, 5), [10, 200, 20, 255]);
      expect(_rgbaAt(textures.front, 1, 6), [30, 40, 200, 255]);
      expect(_rgbaAt(textures.front, 14, 15), [30, 40, 200, 255]);
      expect(_rgbaAt(textures.front, 7, 5), [220, 220, 220, 255]);
      expect(_rgbaAt(textures.front, 8, 8), [220, 220, 220, 255]);
      expect(_rgbaAt(textures.front, 7, 4), [10, 200, 20, 255]);
      expect(_rgbaAt(textures.front, 7, 9), [30, 40, 200, 255]);
    });

    test('when extracting a large left chest, then the 15x14 top is '
        'right-aligned and the 15x14 front and 1x4 lock are left-aligned', () {
      final sheet = _buildLargeChestSheet();

      final textures = extractChestTextures(
        sheet,
        size: ChestSize.large,
        side: ChestSide.left,
      );

      // Top sits at x=1..15, y=2..15; left column x=0 and top rows y=0..1 are transparent.
      expect(_rgbaAt(textures.top, 0, 2), [0, 0, 0, 0]);
      expect(_rgbaAt(textures.top, 1, 2), [255, 0, 0, 255]);
      expect(_rgbaAt(textures.top, 15, 15), [200, 100, 50, 255]);
      expect(_rgbaAt(textures.top, 1, 1), [0, 0, 0, 0]);

      // Front sits at x=0..14, y=2..15; lock is at x=0, y=5..8.
      expect(_rgbaAt(textures.front, 0, 2), [10, 200, 20, 255]);
      expect(_rgbaAt(textures.front, 14, 5), [10, 200, 20, 255]);
      expect(_rgbaAt(textures.front, 1, 6), [30, 40, 200, 255]);
      expect(_rgbaAt(textures.front, 14, 15), [30, 40, 200, 255]);
      expect(_rgbaAt(textures.front, 15, 6), [0, 0, 0, 0]);
      expect(_rgbaAt(textures.front, 0, 5), [220, 220, 220, 255]);
      expect(_rgbaAt(textures.front, 0, 8), [220, 220, 220, 255]);
      expect(_rgbaAt(textures.front, 0, 4), [10, 200, 20, 255]);
      expect(_rgbaAt(textures.front, 0, 9), [30, 40, 200, 255]);
    });

    test('when extracting a large right chest, then the 15x14 top is '
        'left-aligned and the 15x14 front and 1x4 lock are right-aligned', () {
      final sheet = _buildLargeChestSheet();

      final textures = extractChestTextures(
        sheet,
        size: ChestSize.large,
        side: ChestSide.right,
      );

      // Top sits at x=0..14, y=2..15; right column x=15 and top rows y=0..1 are transparent.
      expect(_rgbaAt(textures.top, 0, 2), [255, 0, 0, 255]);
      expect(_rgbaAt(textures.top, 14, 15), [200, 100, 50, 255]);
      expect(_rgbaAt(textures.top, 15, 2), [0, 0, 0, 0]);
      expect(_rgbaAt(textures.top, 0, 1), [0, 0, 0, 0]);

      // Front sits at x=1..15, y=2..15; lock is at x=15, y=5..8.
      expect(_rgbaAt(textures.front, 0, 6), [0, 0, 0, 0]);
      expect(_rgbaAt(textures.front, 1, 2), [10, 200, 20, 255]);
      expect(_rgbaAt(textures.front, 14, 5), [10, 200, 20, 255]);
      expect(_rgbaAt(textures.front, 1, 6), [30, 40, 200, 255]);
      expect(_rgbaAt(textures.front, 15, 15), [30, 40, 200, 255]);
      expect(_rgbaAt(textures.front, 15, 5), [220, 220, 220, 255]);
      expect(_rgbaAt(textures.front, 15, 8), [220, 220, 220, 255]);
      expect(_rgbaAt(textures.front, 15, 4), [10, 200, 20, 255]);
      expect(_rgbaAt(textures.front, 15, 9), [30, 40, 200, 255]);
    });

    test('when size and side are mismatched or the sheet is smaller than '
        '64x64, then an ArgumentError is thrown', () {
      final sheet = img.Image(width: 64, height: 64, numChannels: 4);
      final smallSheet = img.Image(width: 32, height: 64, numChannels: 4);

      expect(() => extractChestTextures(smallSheet), throwsArgumentError);
      expect(
        () => extractChestTextures(sheet, size: ChestSize.large),
        throwsArgumentError,
      );
      expect(
        () => extractChestTextures(sheet, side: ChestSide.left),
        throwsArgumentError,
      );
    });
  });
}

img.Image _buildLargeChestSheet() {
  final sheet = img.Image(width: 64, height: 64, numChannels: 4);
  _paintRotatedRect(
    sheet,
    minX: 20,
    minY: 50,
    maxX: 34,
    maxY: 63,
    red: 200,
    green: 100,
    blue: 50,
  );
  _paintRotatedRect(
    sheet,
    minX: 6,
    minY: 45,
    maxX: 20,
    maxY: 48,
    red: 10,
    green: 200,
    blue: 20,
  );
  _paintRotatedRect(
    sheet,
    minX: 6,
    minY: 21,
    maxX: 20,
    maxY: 30,
    red: 30,
    green: 40,
    blue: 200,
  );
  _paintRotatedRect(
    sheet,
    minX: 60,
    minY: 59,
    maxX: 60,
    maxY: 62,
    red: 220,
    green: 220,
    blue: 220,
  );
  sheet.setPixelRgba(63 - 20, 63 - 50, 255, 0, 0, 255);
  return sheet;
}
