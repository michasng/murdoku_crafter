import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/internal/object_part_asset_path.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('objectPartAssetPath', () {
    test('given any orientation and part of a bed, then its own texture is '
        'bundled', () async {
      final paths = {
        for (final orientation in CardinalDirection.values)
          for (final partIndex in [0, 1])
            objectPartAssetPath(ObjectType.bed, orientation, partIndex),
      };

      expect(paths, hasLength(8));
      for (final path in paths) {
        await rootBundle.load(path);
      }
    });

    test('given the first part facing south, then it is the head', () {
      expect(
        objectPartAssetPath(ObjectType.bed, CardinalDirection.south, 0),
        'assets/objects/red_bed_head_south.png',
      );
    });
  });
}
