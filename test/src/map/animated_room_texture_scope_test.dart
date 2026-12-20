import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/map/index.dart';

const _waterTexture = RoomTexture('wasser');
const _magmaTexture = RoomTexture('magma');
const _oakTexture = RoomTexture('bretter_eiche');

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
          _waterTexture: waterFrames,
          _magmaTexture: magmaFrames,
          _oakTexture: [oakFrame],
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

      expect(seen.last[_waterTexture], same(waterFrames[0]));
      expect(seen.last[_magmaTexture], same(magmaFrames[0]));
    });

    testWidgets('given a texture\'s frame duration elapsed, then it advances '
        'one frame', (tester) async {
      final seen = <Map<RoomTexture, ui.Image>>[];
      await pumpScope(tester, seen);

      await tester.pump();
      await tester.pump(_waterTexture.frameDuration);

      expect(seen.last[_waterTexture], same(waterFrames[1]));
    });

    testWidgets('given less than a texture\'s frame duration elapsed, then it '
        'keeps its frame', (tester) async {
      final seen = <Map<RoomTexture, ui.Image>>[];
      await pumpScope(tester, seen);

      await tester.pump();
      await tester.pump(_magmaTexture.frameDuration * 0.5);

      expect(seen.last[_magmaTexture], same(magmaFrames[0]));
    });

    testWidgets('given the last frame is passed, then it loops back to the '
        'first', (tester) async {
      final seen = <Map<RoomTexture, ui.Image>>[];
      await pumpScope(tester, seen);

      await tester.pump();
      await tester.pump(_waterTexture.frameDuration * waterFrames.length);

      expect(seen.last[_waterTexture], same(waterFrames[0]));
    });

    testWidgets('given a static texture, then it keeps its only frame', (
      tester,
    ) async {
      final seen = <Map<RoomTexture, ui.Image>>[];
      await pumpScope(tester, seen);

      await tester.pump();
      await tester.pump(const Duration(seconds: 5));

      expect(seen.last[_oakTexture], same(oakFrame));
    });

    testWidgets('given animation advances, then firstFramesOf still returns '
        'each texture\'s first frame', (tester) async {
      final firstFrames = <Map<RoomTexture, ui.Image>>[];
      await tester.pumpWidget(
        AnimatedRoomTextureScope(
          frames: {
            _waterTexture: waterFrames,
            _magmaTexture: magmaFrames,
            _oakTexture: [oakFrame],
          },
          child: Builder(
            builder: (context) {
              firstFrames.add(AnimatedRoomTextureScope.firstFramesOf(context));
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pump();
      await tester.pump(_waterTexture.frameDuration);

      expect(firstFrames, hasLength(1));
      expect(firstFrames.single[_waterTexture], same(waterFrames[0]));
      expect(firstFrames.single[_magmaTexture], same(magmaFrames[0]));
      expect(firstFrames.single[_oakTexture], same(oakFrame));
    });

    testWidgets('given only a static RoomTextureScope, then firstFramesOf '
        'returns its images', (tester) async {
      late Map<RoomTexture, ui.Image> firstFrames;
      await tester.pumpWidget(
        RoomTextureScope(
          images: {_oakTexture: oakFrame},
          child: Builder(
            builder: (context) {
              firstFrames = AnimatedRoomTextureScope.firstFramesOf(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(firstFrames[_oakTexture], same(oakFrame));
    });
  });
}
