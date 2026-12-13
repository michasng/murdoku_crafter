import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/assets/index.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/map/index.dart';

Future<Map<RoomTexture, List<ui.Image>>> loadAll() async =>
    loadRoomTextureImages(await listRoomTextures(BundleAssetPathSource()));

void main() {
  group('loadRoomTextureImages', () {
    testWidgets('when loaded, then every frame is square', (tester) async {
      final frames = await tester.runAsync(loadAll) ?? {};

      expect(frames.keys, contains(RoomTexture.defaultTexture));
      for (final image in frames.values.expand((frames) => frames)) {
        expect(image.width, image.height);
      }
    });

    testWidgets('given a vertical spritesheet, then it is sliced into '
        'frames', (tester) async {
      final frames = await tester.runAsync(loadAll) ?? {};

      expect(frames[RoomTexture('wasser')]?.length, 32);
      expect(frames[RoomTexture('wasser_sumpf')]?.length, 32);
      expect(frames[RoomTexture('wasser_tropen')]?.length, 32);
      expect(frames[RoomTexture('lava')]?.length, 20);
      expect(frames[RoomTexture('magma')]?.length, 3);
    });

    testWidgets('given a static texture, then it has a single frame', (
      tester,
    ) async {
      final frames = await tester.runAsync(loadAll) ?? {};

      expect(frames[RoomTexture('bretter_eiche')]?.length, 1);
      expect(frames[RoomTexture('bretter_eiche')]?.single.height, 16);
    });
  });
}
