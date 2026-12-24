import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

import '../assets/asset_path_source_fake.dart';

void main() {
  group('listAreaTextures', () {
    test('given PNGs in the areas folder, when listed, then each is a texture '
        'in alphabetical order', () async {
      const source = AssetPathSourceFake([
        'assets/areas/wasser.png',
        'assets/areas/bretter_eiche.png',
        'assets/persons/steve.png',
      ]);

      final textures = await listAreaTextures(source);

      expect(textures, [
        const AreaTexture('bretter_eiche'),
        const AreaTexture('wasser'),
      ]);
    });
  });

  group('AreaTexture', () {
    test('given a file name, then the display name is formatted', () {
      expect(const AreaTexture('gras_wald').displayName, 'Gras Wald');
    });

    test('given equal file names, then textures are equal', () {
      expect(const AreaTexture('sand'), const AreaTexture('sand'));
      expect(
        const AreaTexture('sand').hashCode,
        const AreaTexture('sand').hashCode,
      );
    });
  });
}
