import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/assets/index.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/map/index.dart';

Future<Map<RoomTexture, List<ui.Image>>> loadAll() async =>
    loadRoomTextureImages(await listRoomTextures(BundleAssetPathSource()));

void main() {
  group('loadRoomTextureImages', () {
    testWidgets('when loaded, then every texture has frames and every frame '
        'is square', (tester) async {
      final frames = await tester.runAsync(loadAll) ?? {};

      expect(frames.keys, contains(RoomTexture.defaultTexture));
      expect(frames.values, everyElement(isNotEmpty));
      for (final image in frames.values.expand((frames) => frames)) {
        expect(image.width, image.height);
      }
    });
  });
}
