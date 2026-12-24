import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';

Future<ui.Image> _createImage() async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(const ui.Rect.fromLTWH(0, 0, 1, 1), ui.Paint());
  return recorder.endRecording().toImage(1, 1);
}

void main() {
  group('AnimatedAreaTextureScope', () {
    const waterTexture = AreaTexture('wasser');
    const magmaTexture = AreaTexture('magma');
    const oakTexture = AreaTexture('bretter_eiche');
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
      List<Map<AreaTexture, ui.Image>> sink,
    ) => tester.pumpWidget(
      AnimatedAreaTextureScope(
        frames: {
          waterTexture: waterFrames,
          magmaTexture: magmaFrames,
          oakTexture: [oakFrame],
        },
        child: Builder(
          builder: (context) {
            sink.add(AreaTextureScope.imagesOf(context));
            return const SizedBox();
          },
        ),
      ),
    );

    testWidgets('when started, then every texture shows its first frame', (
      tester,
    ) async {
      final seen = <Map<AreaTexture, ui.Image>>[];

      await pumpScope(tester, seen);

      expect(seen.last[waterTexture], same(waterFrames[0]));
      expect(seen.last[magmaTexture], same(magmaFrames[0]));
    });

    testWidgets('given a texture\'s frame duration elapsed, then it advances '
        'one frame', (tester) async {
      final seen = <Map<AreaTexture, ui.Image>>[];
      await pumpScope(tester, seen);

      await tester.pump();
      await tester.pump(waterTexture.frameDuration);

      expect(seen.last[waterTexture], same(waterFrames[1]));
    });

    testWidgets('given less than a texture\'s frame duration elapsed, then it '
        'keeps its frame', (tester) async {
      final seen = <Map<AreaTexture, ui.Image>>[];
      await pumpScope(tester, seen);

      await tester.pump();
      await tester.pump(magmaTexture.frameDuration * 0.5);

      expect(seen.last[magmaTexture], same(magmaFrames[0]));
    });

    testWidgets('given the last frame is passed, then it loops back to the '
        'first', (tester) async {
      final seen = <Map<AreaTexture, ui.Image>>[];
      await pumpScope(tester, seen);

      await tester.pump();
      await tester.pump(waterTexture.frameDuration * waterFrames.length);

      expect(seen.last[waterTexture], same(waterFrames[0]));
    });

    testWidgets('given a static texture, then it keeps its only frame', (
      tester,
    ) async {
      final seen = <Map<AreaTexture, ui.Image>>[];
      await pumpScope(tester, seen);

      await tester.pump();
      await tester.pump(const Duration(seconds: 5));

      expect(seen.last[oakTexture], same(oakFrame));
    });

    testWidgets('given animation advances, then firstFramesOf still returns '
        'each texture\'s first frame', (tester) async {
      final firstFrames = <Map<AreaTexture, ui.Image>>[];
      await tester.pumpWidget(
        AnimatedAreaTextureScope(
          frames: {
            waterTexture: waterFrames,
            magmaTexture: magmaFrames,
            oakTexture: [oakFrame],
          },
          child: Builder(
            builder: (context) {
              firstFrames.add(AnimatedAreaTextureScope.firstFramesOf(context));
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pump();
      await tester.pump(waterTexture.frameDuration);

      expect(firstFrames, hasLength(1));
      expect(firstFrames.single[waterTexture], same(waterFrames[0]));
      expect(firstFrames.single[magmaTexture], same(magmaFrames[0]));
      expect(firstFrames.single[oakTexture], same(oakFrame));
    });

    testWidgets('given only a static AreaTextureScope, then firstFramesOf '
        'returns its images', (tester) async {
      late Map<AreaTexture, ui.Image> firstFrames;
      await tester.pumpWidget(
        AreaTextureScope(
          images: {oakTexture: oakFrame},
          child: Builder(
            builder: (context) {
              firstFrames = AnimatedAreaTextureScope.firstFramesOf(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(firstFrames[oakTexture], same(oakFrame));
    });
  });
}
