import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/assets/index.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/map/index.dart';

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
  });
}
