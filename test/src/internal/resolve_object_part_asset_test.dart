import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/internal/multi_cell_object_asset_paths.dart';
import 'package:murdoku_maker/src/internal/resolve_object_part_asset.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('resolveObjectPartAsset', () {
    test('given north, south or east orientation, then it resolves the '
        'matching asset without mirroring', () {
      for (final orientation in const [
        CardinalDirection.north,
        CardinalDirection.south,
        CardinalDirection.east,
      ]) {
        for (var partIndex = 0; partIndex < 2; partIndex++) {
          final asset = resolveObjectPartAsset(
            ObjectType.bed,
            orientation,
            partIndex,
          );
          expect(
            asset.assetPath,
            'assets/objects/bed/${orientation.name}_$partIndex.svg',
          );
          expect(asset.isMirroredHorizontally, isFalse);
        }
      }
    });

    test(
      'given west orientation, then it mirrors the east asset horizontally',
      () {
        for (var partIndex = 0; partIndex < 2; partIndex++) {
          final asset = resolveObjectPartAsset(
            ObjectType.bed,
            CardinalDirection.west,
            partIndex,
          );
          expect(asset.assetPath, 'assets/objects/bed/east_$partIndex.svg');
          expect(asset.isMirroredHorizontally, isTrue);
        }
      },
    );

    test(
      'given any multi-cell object, then all its part assets are bundled',
      () async {
        final paths = multiCellObjectAssetPaths(ObjectType.bed).toList();
        expect(paths, hasLength(6));
        for (final path in paths) {
          await rootBundle.load(path);
        }
      },
    );
  });
}
