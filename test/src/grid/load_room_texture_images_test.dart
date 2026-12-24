import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/assets/index.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';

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

      testWidgets('preserves each frame pixels from a vertical spritesheet', (
        tester,
      ) async {
        const animatedTexture = RoomTexture('water');
        const firstFrameColor = ui.Color(0xFFFF0000);
        const secondFrameColor = ui.Color(0xFF0000FF);

        final pixelValues = await tester.runAsync(() async {
          final sheetBytes = await _createVerticalSheetPngBytes(2, const [
            firstFrameColor,
            secondFrameColor,
          ]);
          final bundle = MemoryAssetBundleFake({
            'assets/rooms/water.png': sheetBytes,
          });
          final frames = await loadRoomTextureImages(const [
            animatedTexture,
          ], bundle: bundle);
          return [
            for (final frame in frames[animatedTexture] ?? <ui.Image>[])
              await _readFirstPixelRgba(frame),
          ];
        });

        expect(pixelValues, [
          [0xFF, 0x00, 0x00, 0xFF],
          [0x00, 0x00, 0xFF, 0xFF],
        ]);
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

Future<Uint8List> _createVerticalSheetPngBytes(
  int frameSizePixels,
  List<ui.Color> frameColors,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  for (var row = 0; row < frameColors.length; row++) {
    canvas.drawRect(
      ui.Rect.fromLTWH(
        0,
        (row * frameSizePixels).toDouble(),
        frameSizePixels.toDouble(),
        frameSizePixels.toDouble(),
      ),
      ui.Paint()..color = frameColors[row],
    );
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    frameSizePixels,
    frameSizePixels * frameColors.length,
  );
  picture.dispose();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes == null ? Uint8List(0) : bytes.buffer.asUint8List();
}

Future<List<int>> _readFirstPixelRgba(ui.Image image) async {
  final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  if (byteData == null) return const [];
  final bytes = byteData.buffer.asUint8List(
    byteData.offsetInBytes,
    byteData.lengthInBytes,
  );
  return bytes.sublist(0, 4);
}
