import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/assets/index.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';

import '../assets/create_png_bytes.dart';
import '../assets/deferred_asset_bundle_fake.dart';
import '../assets/memory_asset_bundle_fake.dart';

Future<Map<AreaTexture, List<ui.Image>>> loadAll() async =>
    loadAreaTextureImages(await listAreaTextures(BundleAssetPathSource()));

void main() {
  group('loadAreaTextureImages', () {
    testWidgets('when loaded, then every texture has frames and every frame '
        'is square', (tester) async {
      final frames = await tester.runAsync(loadAll) ?? {};

      expect(frames.keys, contains(AreaTexture.defaultTexture));
      expect(frames.values, everyElement(isNotEmpty));
      for (final image in frames.values.expand((frames) => frames)) {
        expect(image.width, image.height);
      }
    });

    group('given a custom asset bundle', () {
      testWidgets('returns square frames cropped from each spritesheet', (
        tester,
      ) async {
        const staticTexture = AreaTexture('stone');
        const animatedTexture = AreaTexture('water');

        final frames = await tester.runAsync(() async {
          final bundle = MemoryAssetBundleFake({
            'assets/areas/stone.png': await createPngBytes(2, 2),
            'assets/areas/water.png': await createPngBytes(2, 4),
          });
          return loadAreaTextureImages(const [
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
        const animatedTexture = AreaTexture('water');
        const firstFrameColor = ui.Color(0xFFFF0000);
        const secondFrameColor = ui.Color(0xFF0000FF);

        final pixelValues = await tester.runAsync(() async {
          final sheetBytes = await _createVerticalSheetPngBytes(2, const [
            firstFrameColor,
            secondFrameColor,
          ]);
          final bundle = MemoryAssetBundleFake({
            'assets/areas/water.png': sheetBytes,
          });
          final frames = await loadAreaTextureImages(const [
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
            AreaTexture('stone'),
            AreaTexture('water'),
            AreaTexture('lava'),
          ];

          final result = await tester.runAsync(() async {
            final bundle = DeferredAssetBundleFake();
            final pngBytes = await createPngBytes(2, 2);

            final loadFuture = loadAreaTextureImages(textures, bundle: bundle);
            final requestedBeforeCompletion = bundle.requestedKeys;

            bundle.completeAll({
              'assets/areas/stone.png': pngBytes,
              'assets/areas/water.png': pngBytes,
              'assets/areas/lava.png': pngBytes,
            });
            final frames = await loadFuture;
            return (requestedBeforeCompletion, frames);
          });

          expect(
            result?.$1,
            unorderedEquals([
              'assets/areas/stone.png',
              'assets/areas/water.png',
              'assets/areas/lava.png',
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
