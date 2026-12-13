import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/internal/skin_cutout_source.dart';

void main() {
  group('skinCutoutSource', () {
    test('given a skin taller than wide, then the top square of its width is '
        'cut out', () {
      expect(
        skinCutoutSource(const Size(16, 32)),
        const Rect.fromLTWH(0, 0, 16, 16),
      );
    });

    test('given a skin wider than tall, then a square of its height is cut '
        'out', () {
      expect(
        skinCutoutSource(const Size(64, 32)),
        const Rect.fromLTWH(0, 0, 32, 32),
      );
    });
  });
}
