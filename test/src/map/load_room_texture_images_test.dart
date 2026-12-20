import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/assets/index.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/map/index.dart';

Future<Map<RoomTexture, List<ui.Image>>> loadAll() async =>
    loadRoomTextureImages(await listRoomTextures(BundleAssetPathSource()));

Future<ByteData> _createPngBytes(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()..color = const ui.Color(0xFF336699),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes ?? ByteData(0);
}

final class _FakeBinaryAssetBundle extends CachingAssetBundle {
  _FakeBinaryAssetBundle(this._bytesByKey);

  final Map<String, ByteData> _bytesByKey;

  @override
  Future<ByteData> load(String key) async => _bytesByKey[key] ?? ByteData(0);
}

final class _DeferredBinaryAssetBundle extends CachingAssetBundle {
  final Map<String, Completer<ByteData>> _pendingByKey = {};

  List<String> get requestedKeys => _pendingByKey.keys.toList();

  @override
  Future<ByteData> load(String key) {
    final completer = Completer<ByteData>();
    _pendingByKey[key] = completer;
    return completer.future;
  }

  void completeAll(Map<String, ByteData> bytesByKey) {
    for (final entry in _pendingByKey.entries) {
      entry.value.complete(bytesByKey[entry.key] ?? ByteData(0));
    }
  }
}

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
          final bundle = _FakeBinaryAssetBundle({
            'assets/rooms/stone.png': await _createPngBytes(2, 2),
            'assets/rooms/water.png': await _createPngBytes(2, 4),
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
            final bundle = _DeferredBinaryAssetBundle();
            final pngBytes = await _createPngBytes(2, 2);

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
