import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../tool/build_person_texture.dart';

const _transparent = [0, 0, 0, 0];
const _headColor = [200, 150, 100, 255];
const _bodyColor = [10, 180, 180, 255];
const _rightArmColor = [220, 40, 40, 255];
const _leftArmColor = [40, 220, 40, 255];
const _rightLegColor = [40, 40, 220, 255];
const _leftLegColor = [180, 40, 180, 255];

void _paintRect(
  img.Image image, {
  required int x,
  required int y,
  required int width,
  required int height,
  required List<int> color,
}) {
  for (var dy = 0; dy < height; dy++) {
    for (var dx = 0; dx < width; dx++) {
      image.setPixelRgba(
        x + dx,
        y + dy,
        color[0],
        color[1],
        color[2],
        color[3],
      );
    }
  }
}

List<int> _rgbaAt(img.Image image, int x, int y) {
  final pixel = image.getPixel(x, y);
  return [pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt(), pixel.a.toInt()];
}

img.Image _blankSheet() => img.Image(width: 64, height: 64, numChannels: 4);

img.Image _buildBaseSkinSheet({required int armWidth}) {
  final sheet = _blankSheet();
  _paintRect(sheet, x: 8, y: 8, width: 8, height: 8, color: _headColor);
  _paintRect(sheet, x: 20, y: 20, width: 8, height: 12, color: _bodyColor);
  _paintRect(
    sheet,
    x: 44,
    y: 20,
    width: armWidth,
    height: 12,
    color: _rightArmColor,
  );
  _paintRect(
    sheet,
    x: 36,
    y: 52,
    width: armWidth,
    height: 12,
    color: _leftArmColor,
  );
  _paintRect(sheet, x: 4, y: 20, width: 4, height: 12, color: _rightLegColor);
  _paintRect(sheet, x: 20, y: 52, width: 4, height: 12, color: _leftLegColor);
  return sheet;
}

void main() {
  group('buildPersonTexture', () {
    test('given a wide skin, then it scales the 6 base parts by 8 inside a '
        '4 pixel padding on a 136x264 canvas', () {
      final sheet = _buildBaseSkinSheet(armWidth: 4);

      final texture = buildPersonTexture(sheet, model: SkinModel.wide);

      expect(texture.width, 136);
      expect(texture.height, 264);

      expect(_rgbaAt(texture, 0, 0), _transparent);
      expect(_rgbaAt(texture, 135, 263), _transparent);

      // Head: x=36..99, y=4..67
      expect(_rgbaAt(texture, 36, 4), _headColor);
      expect(_rgbaAt(texture, 99, 67), _headColor);
      expect(_rgbaAt(texture, 35, 4), _transparent);
      expect(_rgbaAt(texture, 100, 67), _transparent);

      // Right arm (viewer's left): x=4..35, y=68..163
      expect(_rgbaAt(texture, 4, 68), _rightArmColor);
      expect(_rgbaAt(texture, 35, 163), _rightArmColor);

      // Body: x=36..99, y=68..163
      expect(_rgbaAt(texture, 36, 68), _bodyColor);
      expect(_rgbaAt(texture, 99, 163), _bodyColor);

      // Left arm (viewer's right): x=100..131, y=68..163
      expect(_rgbaAt(texture, 100, 68), _leftArmColor);
      expect(_rgbaAt(texture, 131, 163), _leftArmColor);

      // Right leg (viewer's left): x=36..67, y=164..259
      expect(_rgbaAt(texture, 36, 164), _rightLegColor);
      expect(_rgbaAt(texture, 67, 259), _rightLegColor);

      // Left leg (viewer's right): x=68..99, y=164..259
      expect(_rgbaAt(texture, 68, 164), _leftLegColor);
      expect(_rgbaAt(texture, 99, 259), _leftLegColor);
    });

    test('given a slim skin, then the 3 pixel arms are centered with a margin '
        'of one scaled pixel', () {
      final sheet = _buildBaseSkinSheet(armWidth: 3);
      // The wide-only 4th arm column must not be read.
      _paintRect(
        sheet,
        x: 47,
        y: 20,
        width: 1,
        height: 12,
        color: [255, 255, 0, 255],
      );

      final texture = buildPersonTexture(sheet, model: SkinModel.slim);

      expect(_rgbaAt(texture, 11, 100), _transparent);
      expect(_rgbaAt(texture, 12, 100), _rightArmColor);
      expect(_rgbaAt(texture, 35, 100), _rightArmColor);
      expect(_rgbaAt(texture, 100, 100), _leftArmColor);
      expect(_rgbaAt(texture, 123, 100), _leftArmColor);
      expect(_rgbaAt(texture, 124, 100), _transparent);
    });

    test('given a head overlay, then it overhangs its base by 4 pixels', () {
      final sheet = _blankSheet();
      _paintRect(sheet, x: 40, y: 8, width: 8, height: 8, color: _headColor);

      final texture = buildPersonTexture(sheet, model: SkinModel.wide);

      // Head overlay: x=32..103, y=0..71
      expect(_rgbaAt(texture, 32, 0), _headColor);
      expect(_rgbaAt(texture, 103, 71), _headColor);
      expect(_rgbaAt(texture, 31, 0), _transparent);
      expect(_rgbaAt(texture, 104, 71), _transparent);
      expect(_rgbaAt(texture, 103, 72), _transparent);
    });

    test('given a body overlay, then it overhangs its base by 2 pixels', () {
      final sheet = _blankSheet();
      _paintRect(sheet, x: 20, y: 36, width: 8, height: 12, color: _bodyColor);

      final texture = buildPersonTexture(sheet, model: SkinModel.wide);

      // Body overlay: x=34..101, y=66..165
      expect(_rgbaAt(texture, 34, 66), _bodyColor);
      expect(_rgbaAt(texture, 101, 165), _bodyColor);
      expect(_rgbaAt(texture, 33, 66), _transparent);
      expect(_rgbaAt(texture, 34, 65), _transparent);
      expect(_rgbaAt(texture, 102, 165), _transparent);
      expect(_rgbaAt(texture, 101, 166), _transparent);
    });

    test('given limb overlays, then they overhang their bases by 2 pixels', () {
      final sheet = _blankSheet();
      _paintRect(
        sheet,
        x: 44,
        y: 36,
        width: 4,
        height: 12,
        color: _rightArmColor,
      );
      _paintRect(
        sheet,
        x: 52,
        y: 52,
        width: 4,
        height: 12,
        color: _leftArmColor,
      );
      _paintRect(
        sheet,
        x: 4,
        y: 36,
        width: 4,
        height: 12,
        color: _rightLegColor,
      );
      _paintRect(
        sheet,
        x: 4,
        y: 52,
        width: 4,
        height: 12,
        color: _leftLegColor,
      );

      final texture = buildPersonTexture(sheet, model: SkinModel.wide);

      // Right arm overlay: x=2..37, y=66..165
      expect(_rgbaAt(texture, 2, 66), _rightArmColor);
      expect(_rgbaAt(texture, 1, 66), _transparent);
      expect(_rgbaAt(texture, 20, 165), _rightArmColor);
      expect(_rgbaAt(texture, 20, 166), _transparent);

      // Left arm overlay: x=98..133, y=66..165
      expect(_rgbaAt(texture, 133, 120), _leftArmColor);
      expect(_rgbaAt(texture, 134, 120), _transparent);

      // Right leg overlay: x=34..69, y=162..261
      expect(_rgbaAt(texture, 34, 261), _rightLegColor);
      expect(_rgbaAt(texture, 34, 262), _transparent);
      expect(_rgbaAt(texture, 33, 200), _transparent);

      // Left leg overlay: x=66..101, y=162..261
      expect(_rgbaAt(texture, 101, 261), _leftLegColor);
      expect(_rgbaAt(texture, 102, 261), _transparent);
    });

    test('given overlapping overlays, then the head is drawn last and the '
        'body first', () {
      final sheet = _buildBaseSkinSheet(armWidth: 4);
      _paintRect(sheet, x: 40, y: 8, width: 8, height: 8, color: _headColor);
      _paintRect(sheet, x: 20, y: 36, width: 8, height: 12, color: _bodyColor);
      _paintRect(
        sheet,
        x: 44,
        y: 36,
        width: 4,
        height: 12,
        color: _rightArmColor,
      );
      _paintRect(
        sheet,
        x: 4,
        y: 36,
        width: 4,
        height: 12,
        color: _rightLegColor,
      );

      final texture = buildPersonTexture(sheet, model: SkinModel.wide);

      // The head overlay covers the body overlay.
      expect(_rgbaAt(texture, 60, 70), _headColor);
      // The arm overlay covers the body overlay.
      expect(_rgbaAt(texture, 36, 120), _rightArmColor);
      // The leg overlay covers the body overlay.
      expect(_rgbaAt(texture, 40, 163), _rightLegColor);
    });

    test('given an overlay wider than its base, then its skin pixels are '
        'unevenly 8 or 9 pixels wide', () {
      final sheet = _blankSheet();
      _paintRect(
        sheet,
        x: 20,
        y: 36,
        width: 1,
        height: 12,
        color: [1, 1, 1, 255],
      );
      _paintRect(
        sheet,
        x: 21,
        y: 36,
        width: 1,
        height: 12,
        color: [2, 2, 2, 255],
      );

      final texture = buildPersonTexture(sheet, model: SkinModel.wide);

      expect(_rgbaAt(texture, 34, 100), [1, 1, 1, 255]);
      expect(_rgbaAt(texture, 42, 100), [1, 1, 1, 255]);
      expect(_rgbaAt(texture, 43, 100), [2, 2, 2, 255]);
      expect(_rgbaAt(texture, 50, 100), [2, 2, 2, 255]);
      expect(_rgbaAt(texture, 51, 100), _transparent);
    });

    test('given partly transparent overlays, then opaque overlays replace '
        'the base, transparent ones keep it and semi-transparent ones blend '
        'with it', () {
      final sheet = _buildBaseSkinSheet(armWidth: 4);
      sheet.setPixelRgba(40, 8, 255, 255, 255, 255);
      sheet.setPixelRgba(20, 36, 250, 0, 0, 128);

      final texture = buildPersonTexture(sheet, model: SkinModel.wide);

      // The hat pixel covers x=32..40, y=0..8.
      expect(_rgbaAt(texture, 40, 8), [255, 255, 255, 255]);
      expect(_rgbaAt(texture, 41, 8), _headColor);
      // The jacket pixel covers x=34..42, y=66..74 over the body base.
      expect(_rgbaAt(texture, 40, 70), [130, 90, 90, 255]);
    });

    test('given no model, then it detects wide vs. slim from the wide-only '
        'back-arm columns', () {
      final wideSheet = _buildBaseSkinSheet(armWidth: 4);
      _paintRect(
        wideSheet,
        x: 54,
        y: 20,
        width: 2,
        height: 12,
        color: [100, 100, 100, 255],
      );
      final slimSheet = _buildBaseSkinSheet(armWidth: 3);

      final wideTexture = buildPersonTexture(wideSheet);
      final slimTexture = buildPersonTexture(slimSheet);

      expect(_rgbaAt(wideTexture, 4, 100), _rightArmColor);
      expect(_rgbaAt(slimTexture, 4, 100), _transparent);
      expect(_rgbaAt(slimTexture, 12, 100), _rightArmColor);
    });

    test('given a legacy 64x32 skin, then the left limbs mirror the right '
        'limbs on the scaled canvas', () {
      final legacySheet = img.Image(width: 64, height: 32, numChannels: 4);
      _paintRect(
        legacySheet,
        x: 4,
        y: 20,
        width: 1,
        height: 12,
        color: [10, 20, 30, 255],
      );
      _paintRect(
        legacySheet,
        x: 44,
        y: 20,
        width: 1,
        height: 12,
        color: [40, 50, 60, 255],
      );

      final texture = buildPersonTexture(legacySheet);

      expect(_rgbaAt(texture, 36, 170), [10, 20, 30, 255]);
      expect(_rgbaAt(texture, 99, 170), [10, 20, 30, 255]);
      expect(_rgbaAt(texture, 4, 100), [40, 50, 60, 255]);
      expect(_rgbaAt(texture, 131, 100), [40, 50, 60, 255]);
    });

    test('given a legacy 64x32 skin with a solid black head overlay, then it '
        'skips the head overlay', () {
      final legacySheet = img.Image(width: 64, height: 32, numChannels: 4);
      _paintRect(
        legacySheet,
        x: 8,
        y: 8,
        width: 8,
        height: 8,
        color: _headColor,
      );
      _paintRect(
        legacySheet,
        x: 40,
        y: 8,
        width: 8,
        height: 8,
        color: [0, 0, 0, 255],
      );

      final texture = buildPersonTexture(legacySheet);

      expect(_rgbaAt(texture, 32, 0), _transparent);
      expect(_rgbaAt(texture, 36, 4), _headColor);
      expect(_rgbaAt(texture, 99, 67), _headColor);
      expect(_rgbaAt(texture, 103, 71), _transparent);
    });

    test('given a legacy 64x32 skin with a non-black head overlay, then it '
        'draws the head overlay', () {
      final legacySheet = img.Image(width: 64, height: 32, numChannels: 4);
      const overlayColor = [255, 0, 0, 255];
      _paintRect(
        legacySheet,
        x: 8,
        y: 8,
        width: 8,
        height: 8,
        color: _headColor,
      );
      _paintRect(
        legacySheet,
        x: 40,
        y: 8,
        width: 8,
        height: 8,
        color: overlayColor,
      );

      final texture = buildPersonTexture(legacySheet);

      expect(_rgbaAt(texture, 32, 0), overlayColor);
      expect(_rgbaAt(texture, 103, 71), overlayColor);
    });

    test('given a sprite sheet smaller than 64x32, then it throws an '
        'ArgumentError', () {
      final tinySheet = img.Image(width: 32, height: 32, numChannels: 4);

      expect(
        () => buildPersonTexture(tinySheet, model: SkinModel.wide),
        throwsArgumentError,
      );
    });
  });
}
