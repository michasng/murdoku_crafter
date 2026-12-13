import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

import '../assets/asset_path_source_fake.dart';

void main() {
  group('listRoomTextures', () {
    test('given PNGs in the rooms folder, when listed, then each is a texture '
        'in alphabetical order', () async {
      const source = AssetPathSourceFake([
        'assets/rooms/wasser.png',
        'assets/rooms/bretter_eiche.png',
        'assets/persons/steve.png',
      ]);

      final textures = await listRoomTextures(source);

      expect(textures, [
        const RoomTexture('bretter_eiche'),
        const RoomTexture('wasser'),
      ]);
    });
  });

  group('RoomTexture', () {
    test('given a file name, then the display name is formatted', () {
      expect(const RoomTexture('gras_wald').displayName, 'Gras Wald');
    });

    test('given equal file names, then textures are equal', () {
      expect(const RoomTexture('sand'), const RoomTexture('sand'));
      expect(
        const RoomTexture('sand').hashCode,
        const RoomTexture('sand').hashCode,
      );
    });
  });
}
