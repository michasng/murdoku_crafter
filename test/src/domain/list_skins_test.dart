import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

import '../assets/asset_path_source_fake.dart';

void main() {
  group('listSkins', () {
    test('given PNGs in the persons folder, when listed, then each is a skin '
        'in alphabetical order', () async {
      const source = AssetPathSourceFake([
        'assets/persons/zuri.png',
        'assets/persons/steve.png',
        'assets/rooms/sand.png',
      ]);

      final skins = await listSkins(source);

      expect(skins, [const Skin('steve'), const Skin('zuri')]);
    });
  });

  group('Skin', () {
    test('given a file name, then the display name is formatted', () {
      expect(const Skin('steve_jr').displayName, 'Steve Jr');
    });

    test('given equal file names, then skins are equal', () {
      expect(const Skin('steve'), const Skin('steve'));
      expect(const Skin('steve').hashCode, const Skin('steve').hashCode);
    });
  });
}
