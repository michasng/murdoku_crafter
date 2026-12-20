import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/assets/index.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/map/index.dart';

import '../assets/create_png_bytes.dart';
import '../assets/deferred_asset_bundle_fake.dart';
import '../assets/memory_asset_bundle_fake.dart';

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

    group('given a custom asset bundle', () {
      testWidgets('returns square frames cropped from each spritesheet', (
        tester,
      ) async {
        const staticTexture = RoomTexture('stone');
        const animatedTexture = RoomTexture('water');

        final frames = await tester.runAsync(() async {
          final bundle = MemoryAssetBundleFake({
            'assets/rooms/stone.png': await createPngBytes(2, 2),
            'assets/rooms/water.png': await createPngBytes(2, 4),
          });
          return loadRoomTextureImages(const [
            staticTexture,
            animatedTexture,
          ], bundle: bundle);
        });

        expect(frames?[staticTexture], hasLength(1));
        expect(frames?[staticTexture]?.single.width, 2);
        expect(frames?[staticTexture]?.single.height, 2);
        expect(frames?[animatedTexture], hasLength(2));
        for (final frame in frames?[animatedTexture] ?? <ui.Image>[]) {
          expect(frame.width, 2);
          expect(frame.height, 2);
        }
      });

      testWidgets(
        'requests all texture assets concurrently before any completes',
        (tester) async {
          const textures = [
            RoomTexture('stone'),
            RoomTexture('water'),
            RoomTexture('lava'),
          ];

          final result = await tester.runAsync(() async {
            final bundle = DeferredAssetBundleFake();
            final pngBytes = await createPngBytes(2, 2);

            final loadFuture = loadRoomTextureImages(textures, bundle: bundle);
            final requestedBeforeCompletion = bundle.requestedKeys;

            bundle.completeAll({
              'assets/rooms/stone.png': pngBytes,
              'assets/rooms/water.png': pngBytes,
              'assets/rooms/lava.png': pngBytes,
            });
            final frames = await loadFuture;
            return (requestedBeforeCompletion, frames);
          });

          expect(
            result?.$1,
            unorderedEquals([
              'assets/rooms/stone.png',
              'assets/rooms/water.png',
              'assets/rooms/lava.png',
            ]),
          );
          expect(result?.$2.keys, textures);
        },
      );
    });
  });
}
