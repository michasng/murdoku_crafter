import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/room_texture_image.dart';

Future<ui.Image> _createImage() {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder);
  return recorder.endRecording().toImage(1, 1);
}

void main() {
  group('roomTextureImage', () {
    testWidgets('given a known texture, then its image is used', (
      tester,
    ) async {
      const sand = RoomTexture('sand');
      final defaultImage = await tester.runAsync(_createImage);
      final sandImage = await tester.runAsync(_createImage);

      final image = roomTextureImage({
        RoomTexture.defaultTexture: ?defaultImage,
        sand: ?sandImage,
      }, sand);

      expect(image, same(sandImage));
    });

    testWidgets('given an unknown texture, then the default image is used', (
      tester,
    ) async {
      final defaultImage = await tester.runAsync(_createImage);

      final image = roomTextureImage({
        RoomTexture.defaultTexture: ?defaultImage,
      }, const RoomTexture('oak_planks'));

      expect(image, same(defaultImage));
    });
  });
}
