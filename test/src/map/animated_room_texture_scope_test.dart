import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/map/index.dart';

Future<ui.Image> _createImage() async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(const ui.Rect.fromLTWH(0, 0, 1, 1), ui.Paint());
  return recorder.endRecording().toImage(1, 1);
}

void main() {
  group('AnimatedRoomTextureScope', () {
    late List<ui.Image> waterFrames;
    late List<ui.Image> magmaFrames;
    late ui.Image oakFrame;

    setUp(() async {
      waterFrames = [for (var i = 0; i < 3; i++) await _createImage()];
      magmaFrames = [for (var i = 0; i < 3; i++) await _createImage()];
      oakFrame = await _createImage();
    });

    Future<void> pumpScope(
      WidgetTester tester,
      List<Map<RoomTexture, ui.Image>> sink,
    ) => tester.pumpWidget(
      AnimatedRoomTextureScope(
        frames: {
          RoomTexture('wasser'): waterFrames,
          RoomTexture('magma'): magmaFrames,
          RoomTexture('bretter_eiche'): [oakFrame],
        },
        child: Builder(
          builder: (context) {
            sink.add(RoomTextureScope.imagesOf(context));
            return const SizedBox();
          },
        ),
      ),
    );

    testWidgets('when started, then every texture shows its first frame', (
      tester,
    ) async {
      final seen = <Map<RoomTexture, ui.Image>>[];

      await pumpScope(tester, seen);

      expect(seen.last[RoomTexture('wasser')], same(waterFrames[0]));
      expect(seen.last[RoomTexture('magma')], same(magmaFrames[0]));
    });

    testWidgets('given 0.1 seconds elapsed, then water advances but magma '
        'does not', (tester) async {
      final seen = <Map<RoomTexture, ui.Image>>[];
      await pumpScope(tester, seen);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(seen.last[RoomTexture('wasser')], same(waterFrames[1]));
      expect(seen.last[RoomTexture('magma')], same(magmaFrames[0]));
    });

    testWidgets('given 0.4 seconds elapsed, then magma advances one frame', (
      tester,
    ) async {
      final seen = <Map<RoomTexture, ui.Image>>[];
      await pumpScope(tester, seen);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(seen.last[RoomTexture('magma')], same(magmaFrames[1]));
    });

    testWidgets('given the last frame is passed, then it loops back to the '
        'first', (tester) async {
      final seen = <Map<RoomTexture, ui.Image>>[];
      await pumpScope(tester, seen);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(seen.last[RoomTexture('wasser')], same(waterFrames[0]));
    });

    testWidgets('given a static texture, then it keeps its only frame', (
      tester,
    ) async {
      final seen = <Map<RoomTexture, ui.Image>>[];
      await pumpScope(tester, seen);

      await tester.pump();
      await tester.pump(const Duration(seconds: 5));

      expect(seen.last[RoomTexture('bretter_eiche')], same(oakFrame));
    });
  });
}
