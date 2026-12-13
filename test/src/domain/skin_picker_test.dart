import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

void main() {
  group('SkinPicker', () {
    const alex = Skin('alex');
    const kai = Skin('kai');
    const zuri = Skin('zuri');

    test('given some skins are unavailable, when picking many times, then only '
        'the unused skin is picked', () {
      final picker = SkinPicker(
        random: Random(1),
        skins: const [alex, kai, zuri],
      );

      final picked = {
        for (var count = 0; count < 20; count++)
          picker.pick(unavailable: const [alex, kai]),
      };

      expect(picked, {zuri});
    });

    test('given all skins are unavailable, when picking many times, then '
        'duplicates are allowed and every skin can occur', () {
      final picker = SkinPicker(random: Random(1), skins: const [alex, kai]);

      final picked = {
        for (var count = 0; count < 50; count++)
          picker.pick(unavailable: const [alex, kai]),
      };

      expect(picked, {alex, kai});
    });

    test('given no skins exist, when picking, then the default skin is '
        'returned', () {
      final picker = SkinPicker(random: Random(1), skins: const []);

      expect(picker.pick(unavailable: const []), Skin.defaultSkin);
    });
  });
}
