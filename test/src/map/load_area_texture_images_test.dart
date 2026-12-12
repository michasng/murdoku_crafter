import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/map/index.dart';

void main() {
  group('loadAreaTextureImages', () {
    testWidgets('when loaded, then every frame is square', (tester) async {
      final frames = await tester.runAsync(loadAreaTextureImages) ?? {};

      expect(frames.keys, unorderedEquals(AreaTexture.values));
      for (final image in frames.values.expand((frames) => frames)) {
        expect(image.width, image.height);
      }
    });

    testWidgets('given a vertical spritesheet, then it is sliced into '
        'frames', (tester) async {
      final frames = await tester.runAsync(loadAreaTextureImages) ?? {};

      expect(frames[AreaTexture.waterStill]?.length, 32);
      expect(frames[AreaTexture.waterStillSwamp]?.length, 32);
      expect(frames[AreaTexture.waterStillTropical]?.length, 32);
      expect(frames[AreaTexture.lavaStill]?.length, 20);
      expect(frames[AreaTexture.magma]?.length, 3);
    });

    testWidgets('given a static texture, then it has a single frame', (
      tester,
    ) async {
      final frames = await tester.runAsync(loadAreaTextureImages) ?? {};

      expect(frames[AreaTexture.oakPlanks]?.length, 1);
      expect(frames[AreaTexture.oakPlanks]?.single.height, 16);
    });
  });
}
