import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/assets/index.dart';

void main() {
  group('formatAssetName', () {
    test('given a snake_case name, then words are capitalized', () {
      expect(formatAssetName('bretter_eiche'), 'Bretter Eiche');
    });

    test('given repeated separators, then empty words are skipped', () {
      expect(formatAssetName('_steve__x_'), 'Steve X');
    });
  });
}
