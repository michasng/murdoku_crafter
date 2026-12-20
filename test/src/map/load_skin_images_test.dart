import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/assets/index.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/map/index.dart';

Future<ByteData> _createPngBytes(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()..color = const ui.Color(0xFF996633),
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
  group('loadSkinImages', () {
    testWidgets('given the bundled skins, when loaded, then each has an image '
        'including the default skin', (tester) async {
      final skins = await tester.runAsync(
        () => listSkins(BundleAssetPathSource()),
      );

      final images = await tester.runAsync(() => loadSkinImages(skins ?? []));

      expect(skins, contains(Skin.defaultSkin));
      expect(images?.keys, skins);
    });

    group('given a custom asset bundle', () {
      testWidgets('returns a decoded image for each skin', (tester) async {
        const alice = Skin('alice');
        const bob = Skin('bob');

        final images = await tester.runAsync(() async {
          final bundle = _FakeBinaryAssetBundle({
            'assets/persons/alice.png': await _createPngBytes(4, 6),
            'assets/persons/bob.png': await _createPngBytes(8, 10),
          });
          return loadSkinImages(const [alice, bob], bundle: bundle);
        });

        expect(images?[alice]?.width, 4);
        expect(images?[alice]?.height, 6);
        expect(images?[bob]?.width, 8);
        expect(images?[bob]?.height, 10);
      });

      testWidgets(
        'requests all skin assets concurrently before any completes',
        (tester) async {
          const skins = [Skin('alice'), Skin('bob'), Skin('clara')];

          final result = await tester.runAsync(() async {
            final bundle = _DeferredBinaryAssetBundle();
            final pngBytes = await _createPngBytes(4, 4);

            final loadFuture = loadSkinImages(skins, bundle: bundle);
            final requestedBeforeCompletion = bundle.requestedKeys;

            bundle.completeAll({
              'assets/persons/alice.png': pngBytes,
              'assets/persons/bob.png': pngBytes,
              'assets/persons/clara.png': pngBytes,
            });
            final images = await loadFuture;
            return (requestedBeforeCompletion, images);
          });

          expect(
            result?.$1,
            unorderedEquals([
              'assets/persons/alice.png',
              'assets/persons/bob.png',
              'assets/persons/clara.png',
            ]),
          );
          expect(result?.$2.keys, skins);
        },
      );
    });
  });
}
