import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/object_part_asset_path.dart';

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

      expect(paths, hasLength(8));
      for (final path in paths) {
        await rootBundle.load(path);
      }
    });

    test('given a large chest, then each part has its own texture regardless '
        'of orientation', () async {
      final largeChest = ObjectType.chest.otherVariants.single;
      final paths = [
        for (final partIndex in [0, 1])
          objectPartAssetPath(
            ObjectType.chest,
            largeChest,
            ObjectType.defaultOrientation,
            partIndex,
          ),
      ];

      expect(paths, [
        'assets/objects/large_chest_left.png',
        'assets/objects/large_chest_right.png',
      ]);
      for (final path in paths) {
        await rootBundle.load(path);
      }
    });

    test('given the first part facing south, then it is the head', () {
      expect(
        objectPartAssetPath(
          ObjectType.bed,
          ObjectType.bed.defaultVariant,
          CardinalDirection.south,
          0,
        ),
        'assets/objects/red_bed_head_south.png',
      );
    });
  });
}
