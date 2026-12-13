import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/object_part_asset_path.dart';

import '../multi_cell_variant_of.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('objectPartAssetPath', () {
    test('given any orientation and part of a bed, then its own texture is '
        'bundled', () async {
      final paths = {
        for (final orientation in CardinalDirection.values)
          for (final partIndex in [0, 1])
            objectPartAssetPath(
              ObjectType.bed,
              ObjectType.bed.defaultVariant,
              orientation,
              partIndex,
            ),
      };

      expect(paths, hasLength(CardinalDirection.values.length * 2));
      for (final path in paths) {
        await rootBundle.load(path);
      }
    });

    test('given a large chest, then each part has its own bundled texture '
        'regardless of orientation', () async {
      final largeChest = multiCellVariantOf(ObjectType.chest);
      List<String> pathsFacing(CardinalDirection orientation) => [
        for (
          var partIndex = 0;
          partIndex < largeChest.footprint.length;
          partIndex++
        )
          objectPartAssetPath(
            ObjectType.chest,
            largeChest,
            orientation,
            partIndex,
          ),
      ];

      final paths = pathsFacing(ObjectType.defaultOrientation);

      expect(paths.toSet(), hasLength(largeChest.footprint.length));
      for (final orientation in CardinalDirection.values) {
        expect(pathsFacing(orientation), paths);
      }
      for (final path in paths) {
        await rootBundle.load(path);
      }
    });
  });
}
