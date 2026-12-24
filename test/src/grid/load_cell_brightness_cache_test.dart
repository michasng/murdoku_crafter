import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';

Future<ui.Image> _solidImage(int red, int green, int blue) {
  final bytes = Uint8List.fromList([
    for (var pixel = 0; pixel < 4; pixel++) ...[red, green, blue, 255],
  ]);
  final completer = Completer<ui.Image>();
  ui.decodeImageFromPixels(
    bytes,
    2,
    2,
    ui.PixelFormat.rgba8888,
    completer.complete,
  );
  return completer.future;
}

void main() {
  group('loadCellBrightnessCache', () {
    testWidgets('classifies real bundled room textures and composited objects '
        'from rendered pixels', (tester) async {
      const snow = RoomTexture('schnee');
      const obsidian = RoomTexture('obsidian');

      final cache = await tester.runAsync(() async {
        final frames = await loadRoomTextureImages(const [snow, obsidian]);
        return loadCellBrightnessCache(roomTextureFrames: frames);
      });

      expect(cache?.resolveBrightness(roomTexture: snow), ui.Brightness.light);
      expect(
        cache?.resolveBrightness(roomTexture: obsidian),
        ui.Brightness.dark,
      );
      expect(
        cache?.resolveBrightness(
          roomTexture: snow,
          objectType: ObjectType.ore,
          objectVariant: ObjectType.ore.variantWithId('deepslate_coal_ore'),
        ),
        ui.Brightness.dark,
      );
      expect(
        cache?.resolveBrightness(
          roomTexture: obsidian,
          objectType: ObjectType.bed,
          objectOrientation: CardinalDirection.south,
          objectPartIndex: 0,
        ),
        ui.Brightness.dark,
      );
      expect(
        cache?.resolveBrightness(
          roomTexture: obsidian,
          objectType: ObjectType.chest,
          objectVariant: ObjectType.chest.variantWithId('large_chest'),
          objectPartIndex: 1,
        ),
        ui.Brightness.dark,
      );
    });

    testWidgets('uses the first frame of an animated room texture', (
      tester,
    ) async {
      const animated = RoomTexture('animated');

      final brightness = await tester.runAsync(() async {
        final darkFrame = await _solidImage(15, 15, 20);
        final lightFrame = await _solidImage(250, 250, 250);
        final cache = await loadCellBrightnessCache(
          roomTextureFrames: {
            animated: [darkFrame, lightFrame],
          },
        );
        darkFrame.dispose();
        lightFrame.dispose();
        return cache.resolveBrightness(roomTexture: animated);
      });

      expect(brightness, ui.Brightness.dark);
    });
  });
}
