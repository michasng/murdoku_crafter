import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/assets/index.dart';

import 'asset_path_source_fake.dart';

void main() {
  group('listAssetNames', () {
    test('given PNGs in several folders, when listing one, then only its '
        'names are returned without extension', () async {
      const source = AssetPathSourceFake([
        'assets/areas/sand.png',
        'assets/persons/steve.png',
        'assets/areas/andesit.png',
      ]);

      final names = await listAssetNames(source, 'assets/areas');

      expect(names, ['andesit', 'sand']);
    });

    test('given unsorted PNGs, when listing, then they are sorted '
        'alphabetically', () async {
      const source = AssetPathSourceFake([
        'assets/areas/wasser_sumpf.png',
        'assets/areas/wasser.png',
        'assets/areas/bretter_eiche.png',
      ]);

      final names = await listAssetNames(source, 'assets/areas');

      expect(names, ['bretter_eiche', 'wasser', 'wasser_sumpf']);
    });

    test('given other files and nested folders, when listing, then they are '
        'ignored', () async {
      const source = AssetPathSourceFake([
        'assets/areas/sand.png',
        'assets/areas/readme.txt',
        'assets/areas/old/kies.png',
        'assets/areas_extra/ton.png',
      ]);

      final names = await listAssetNames(source, 'assets/areas');

      expect(names, ['sand']);
    });
  });

  group('formatAssetName', () {
    test('given underscores, then words are capitalized and spaced', () {
      expect(formatAssetName('bretter_eiche'), 'Bretter Eiche');
    });

    test('given a single word, then it is capitalized', () {
      expect(formatAssetName('steve'), 'Steve');
    });
  });
}
