import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/object_asset_path.dart';
import 'package:murdoku_crafter/src/internal/window_asset_path.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('windowAssetPath', () {
    test('given any wall orientation, then its texture is bundled', () async {
      for (final orientation in BorderEdgeOrientation.values) {
        await rootBundle.load(windowAssetPath(orientation));
      }
    });

    test('given a horizontal wall, then the catalog texture is used', () {
      expect(
        windowAssetPath(BorderEdgeOrientation.horizontal),
        objectAssetPath(ObjectType.window.defaultVariant),
      );
    });

    test('given a vertical wall, then the vertical texture is used', () {
      expect(
        windowAssetPath(BorderEdgeOrientation.vertical),
        'assets/objects/window_vertical.png',
      );
    });
  });
}
