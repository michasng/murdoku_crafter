import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/map/index.dart';

void main() {
  group('loadRoomTextureImages', () {
    testWidgets('when loaded, then every frame is square', (tester) async {
      final frames = await tester.runAsync(loadRoomTextureImages) ?? {};

      expect(frames.keys, unorderedEquals(RoomTexture.values));
      for (final image in frames.values.expand((frames) => frames)) {
        expect(image.width, image.height);
      }
    });

    testWidgets('given a vertical spritesheet, then it is sliced into '
        'frames', (tester) async {
      final frames = await tester.runAsync(loadRoomTextureImages) ?? {};

      expect(frames[RoomTexture.waterStill]?.length, 32);
      expect(frames[RoomTexture.waterStillSwamp]?.length, 32);
      expect(frames[RoomTexture.waterStillTropical]?.length, 32);
      expect(frames[RoomTexture.lavaStill]?.length, 20);
      expect(frames[RoomTexture.magma]?.length, 3);
    });

    testWidgets('given a static texture, then it has a single frame', (
      tester,
    ) async {
      final frames = await tester.runAsync(loadRoomTextureImages) ?? {};

      expect(frames[RoomTexture.oakPlanks]?.length, 1);
      expect(frames[RoomTexture.oakPlanks]?.single.height, 16);
    });
  });
}
