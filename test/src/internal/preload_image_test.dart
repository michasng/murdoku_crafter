import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/internal/preload_image.dart';

import '../assets/create_png_bytes.dart';
import '../assets/encode_asset_manifest.dart';
import '../assets/memory_asset_bundle_fake.dart';

void main() {
  group('preloadImage', () {
    group('given a custom asset bundle', () {
      testWidgets('loads the image from the injected bundle', (tester) async {
        const assetPath = 'assets/test/custom_object.png';

        final requestedKeys = await tester.runAsync(() async {
          final bundle = MemoryAssetBundleFake({
            'AssetManifest.bin': encodeAssetManifest(const [assetPath]),
            assetPath: await createPngBytes(2, 2),
          });

          await preloadImage(assetPath, bundle: bundle);
          return bundle.requestedKeys;
        });

        expect(requestedKeys, contains(assetPath));
      });
    });
  });
}
