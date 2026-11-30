import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/connected_textures/index.dart';
import 'package:murdoku_maker/src/domain/index.dart';

import 'connected_object_asset_path_test.dart' show masksByVariants;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('connectedObjectAssetPaths', () {
    for (final objectType in ObjectType.values.where(
      (type) => type.hasConnectedTextures,
    )) {
      test('given ${objectType.name}s, then the preloaded variants are '
          'exactly the valid variant combinations', () {
        final assetPaths = connectedObjectAssetPaths(objectType);

        expect(assetPaths, hasLength(connectedTextureVariantCount));
        expect(assetPaths.toSet(), {
          for (final (sides: _, corners: _, :mask) in masksByVariants)
            'assets/objects/${objectType.name}/$mask.svg',
        });
      });

      test('given ${objectType.name}s, then every preloaded variant file '
          'is bundled', () async {
        for (final assetPath in connectedObjectAssetPaths(objectType)) {
          await rootBundle.load(assetPath);
        }
      });
    }
  });
}
