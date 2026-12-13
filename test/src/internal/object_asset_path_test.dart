import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/object_asset_path.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('objectAssetPath', () {
    test('given any variant of any object type, then its single-cell picture is bundled', () async {
      for (final objectType in ObjectType.values) {
        for (final variant in objectType.variants.where(
          (variant) => !variant.isMultiCell,
        )) {
          await rootBundle.load(objectAssetPath(variant));
        }
      }
    });

    test('given a variant, then its path is named after its ID', () {
      expect(
        objectAssetPath(const ObjectVariant('sticky_piston')),
        'assets/objects/sticky_piston.png',
      );
    });
  });
}
