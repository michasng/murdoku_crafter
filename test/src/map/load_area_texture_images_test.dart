import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/map/index.dart';

void main() {
  group('loadAreaTextureImages', () {
    testWidgets('when loaded, then every texture has a square image', (
      tester,
    ) async {
      final images = await tester.runAsync(loadAreaTextureImages) ?? {};

      expect(images.keys, unorderedEquals(AreaTexture.values));
      for (final image in images.values) {
        expect(image.width, image.height);
      }
    });

    testWidgets('given a vertical spritesheet, then only its first frame is '
        'kept', (tester) async {
      final images = await tester.runAsync(loadAreaTextureImages) ?? {};

      expect(images[AreaTexture.waterStill]?.height, 16);
      expect(images[AreaTexture.magma]?.height, 16);
    });
  });
}
