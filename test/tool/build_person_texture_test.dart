import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../tool/build_person_texture.dart';

void _paintRect(
  img.Image image, {
  required int x,
  required int y,
  required int width,
  required int height,
  required int red,
  required int green,
  required int blue,
  int alpha = 255,
}) {
  for (var dy = 0; dy < height; dy++) {
    for (var dx = 0; dx < width; dx++) {
      image.setPixelRgba(x + dx, y + dy, red, green, blue, alpha);
    }
  }
}

List<int> _rgbaAt(img.Image image, int x, int y) {
  final pixel = image.getPixel(x, y);
  return [pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt(), pixel.a.toInt()];
}

img.Image _buildBaseSkinSheet({required int armWidth}) {
  final sheet = img.Image(width: 64, height: 64, numChannels: 4);
  // Head
  _paintRect(
    sheet,
    x: 8,
    y: 8,
    width: 8,
    height: 8,
    red: 200,
    green: 150,
    blue: 100,
  );
  // Body
  _paintRect(
    sheet,
    x: 20,
    y: 20,
    width: 8,
    height: 12,
    red: 10,
    green: 180,
    blue: 180,
  );
  // Right arm (viewer's left)
  _paintRect(
    sheet,
    x: 44,
    y: 20,
    width: armWidth,
    height: 12,
    red: 220,
    green: 40,
    blue: 40,
  );
  // Left arm (viewer's right)
  _paintRect(
    sheet,
    x: 36,
    y: 52,
    width: armWidth,
    height: 12,
    red: 40,
    green: 220,
    blue: 40,
  );
  // Right leg (viewer's left)
  _paintRect(
    sheet,
    x: 4,
    y: 20,
    width: 4,
    height: 12,
    red: 40,
    green: 40,
    blue: 220,
  );
  // Left leg (viewer's right)
  _paintRect(
    sheet,
    x: 20,
    y: 52,
    width: 4,
    height: 12,
    red: 180,
    green: 40,
    blue: 180,
  );
  return sheet;
}

void main() {
  group('buildPersonTexture', () {
    test('when given a wide skin sprite sheet, then it composes all 6 front '
        'body parts onto a 16x32 canvas', () {
      final sheet = _buildBaseSkinSheet(armWidth: 4);

      final texture = buildPersonTexture(sheet, model: SkinModel.wide);

      expect(texture.width, 16);
      expect(texture.height, 32);

      // Transparent margins beside head and legs.
      expect(_rgbaAt(texture, 0, 0), [0, 0, 0, 0]);
      expect(_rgbaAt(texture, 3, 7), [0, 0, 0, 0]);
      expect(_rgbaAt(texture, 12, 0), [0, 0, 0, 0]);
      expect(_rgbaAt(texture, 3, 20), [0, 0, 0, 0]);
      expect(_rgbaAt(texture, 12, 31), [0, 0, 0, 0]);

      // Head: x=4..11, y=0..7
      expect(_rgbaAt(texture, 4, 0), [200, 150, 100, 255]);
      expect(_rgbaAt(texture, 11, 7), [200, 150, 100, 255]);

      // Right arm (viewer's left): x=0..3, y=8..19
      expect(_rgbaAt(texture, 0, 8), [220, 40, 40, 255]);
      expect(_rgbaAt(texture, 3, 19), [220, 40, 40, 255]);

      // Body: x=4..11, y=8..19
      expect(_rgbaAt(texture, 4, 8), [10, 180, 180, 255]);
      expect(_rgbaAt(texture, 11, 19), [10, 180, 180, 255]);

      // Left arm (viewer's right): x=12..15, y=8..19
      expect(_rgbaAt(texture, 12, 8), [40, 220, 40, 255]);
      expect(_rgbaAt(texture, 15, 19), [40, 220, 40, 255]);

      // Right leg (viewer's left): x=4..7, y=20..31
      expect(_rgbaAt(texture, 4, 20), [40, 40, 220, 255]);
      expect(_rgbaAt(texture, 7, 31), [40, 40, 220, 255]);

      // Left leg (viewer's right): x=8..11, y=20..31
      expect(_rgbaAt(texture, 8, 20), [180, 40, 180, 255]);
      expect(_rgbaAt(texture, 11, 31), [180, 40, 180, 255]);
    });

    test('when given a slim skin sprite sheet, then it centers the 3px arms '
        'inside the 16x32 canvas with 1px transparent side margins', () {
      final sheet = _buildBaseSkinSheet(armWidth: 3);
      // Paint the 4th column in the sprite sheet to verify slim mode does not read it.
      _paintRect(
        sheet,
        x: 47,
        y: 20,
        width: 1,
        height: 12,
        red: 255,
        green: 255,
        blue: 0,
      );
      _paintRect(
        sheet,
        x: 39,
        y: 52,
        width: 1,
        height: 12,
        red: 255,
        green: 255,
        blue: 0,
      );

      final texture = buildPersonTexture(sheet, model: SkinModel.slim);

      expect(texture.width, 16);
      expect(texture.height, 32);

      // Outer columns are transparent.
      expect(_rgbaAt(texture, 0, 8), [0, 0, 0, 0]);
      expect(_rgbaAt(texture, 0, 19), [0, 0, 0, 0]);
      expect(_rgbaAt(texture, 15, 8), [0, 0, 0, 0]);
      expect(_rgbaAt(texture, 15, 19), [0, 0, 0, 0]);

      // Right arm sits at x=1..3, left arm at x=12..14.
      expect(_rgbaAt(texture, 1, 8), [220, 40, 40, 255]);
      expect(_rgbaAt(texture, 3, 19), [220, 40, 40, 255]);
      expect(_rgbaAt(texture, 12, 8), [40, 220, 40, 255]);
      expect(_rgbaAt(texture, 14, 19), [40, 220, 40, 255]);
    });

    test('when overlay pixels are present, then opaque overlays replace base, '
        'transparent overlays preserve base, and semi-transparent overlays '
        'alpha-blend over base', () {
      final sheet = _buildBaseSkinSheet(armWidth: 4);
      // Opaque hat pixel at head (0, 0) -> canvas (4, 0)
      sheet.setPixelRgba(40, 8, 255, 255, 255, 255);
      // Semi-transparent jacket pixel (alpha 128 ~ 50%) over body (10, 180, 180)
      sheet.setPixelRgba(20, 36, 250, 0, 0, 128);
      // Opaque overlay pixels on right sleeve, left sleeve, right pants, left pants
      sheet.setPixelRgba(44, 36, 1, 2, 3, 255);
      sheet.setPixelRgba(52, 52, 4, 5, 6, 255);
      sheet.setPixelRgba(4, 36, 7, 8, 9, 255);
      sheet.setPixelRgba(4, 52, 10, 11, 12, 255);

      final texture = buildPersonTexture(sheet, model: SkinModel.wide);

      // Opaque overlay replaces base; neighboring transparent overlay keeps base.
      expect(_rgbaAt(texture, 4, 0), [255, 255, 255, 255]);
      expect(_rgbaAt(texture, 5, 0), [200, 150, 100, 255]);

      // Semi-transparent overlay blends with opaque base.
      expect(_rgbaAt(texture, 4, 8), [130, 90, 90, 255]);

      // All limb overlays are composited at their matching target positions.
      expect(_rgbaAt(texture, 0, 8), [1, 2, 3, 255]);
      expect(_rgbaAt(texture, 12, 8), [4, 5, 6, 255]);
      expect(_rgbaAt(texture, 4, 20), [7, 8, 9, 255]);
      expect(_rgbaAt(texture, 8, 20), [10, 11, 12, 255]);
    });

    test('when model is omitted, then it auto-detects wide vs. slim from the '
        'wide-only back-arm columns', () {
      final wideSheet = _buildBaseSkinSheet(armWidth: 4);
      _paintRect(
        wideSheet,
        x: 54,
        y: 20,
        width: 2,
        height: 12,
        red: 100,
        green: 100,
        blue: 100,
      );
      final slimSheet = _buildBaseSkinSheet(armWidth: 3);

      final wideTexture = buildPersonTexture(wideSheet);
      final slimTexture = buildPersonTexture(slimSheet);

      expect(_rgbaAt(wideTexture, 0, 8), [220, 40, 40, 255]);
      expect(_rgbaAt(wideTexture, 15, 8), [40, 220, 40, 255]);
      expect(_rgbaAt(slimTexture, 0, 8), [0, 0, 0, 0]);
      expect(_rgbaAt(slimTexture, 15, 8), [0, 0, 0, 0]);
      expect(_rgbaAt(slimTexture, 1, 8), [220, 40, 40, 255]);
      expect(_rgbaAt(slimTexture, 14, 8), [40, 220, 40, 255]);
    });

    test('when the sprite sheet is a legacy 64x32 skin, then left limbs '
        'mirror the right limbs', () {
      final legacySheet = img.Image(width: 64, height: 32, numChannels: 4);
      _paintRect(
        legacySheet,
        x: 4,
        y: 20,
        width: 1,
        height: 12,
        red: 10,
        green: 20,
        blue: 30,
      );
      _paintRect(
        legacySheet,
        x: 44,
        y: 20,
        width: 1,
        height: 12,
        red: 40,
        green: 50,
        blue: 60,
      );

      final texture = buildPersonTexture(legacySheet);

      expect(_rgbaAt(texture, 4, 20), [10, 20, 30, 255]);
      expect(_rgbaAt(texture, 11, 20), [10, 20, 30, 255]);
      expect(_rgbaAt(texture, 0, 8), [40, 50, 60, 255]);
      expect(_rgbaAt(texture, 15, 8), [40, 50, 60, 255]);
    });

    test('when the sprite sheet is smaller than 64x32, then an ArgumentError '
        'is thrown', () {
      final tinySheet = img.Image(width: 32, height: 32, numChannels: 4);

      expect(
        () => buildPersonTexture(tinySheet, model: SkinModel.wide),
        throwsArgumentError,
      );
    });
  });
}
