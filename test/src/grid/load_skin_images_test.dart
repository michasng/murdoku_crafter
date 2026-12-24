import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/assets/index.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';

import '../assets/create_png_bytes.dart';
import '../assets/deferred_asset_bundle_fake.dart';
import '../assets/memory_asset_bundle_fake.dart';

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
          final bundle = MemoryAssetBundleFake({
            'assets/persons/alice.png': await createPngBytes(4, 6),
            'assets/persons/bob.png': await createPngBytes(8, 10),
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
            final bundle = DeferredAssetBundleFake();
            final pngBytes = await createPngBytes(4, 4);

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
