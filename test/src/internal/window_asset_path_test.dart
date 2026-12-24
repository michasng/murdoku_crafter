import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/object_asset_path.dart';
import 'package:murdoku_crafter/src/internal/window_asset_path.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('windowAssetPath', () {
    test(
      'given any area edge orientation, then its texture is bundled',
      () async {
        for (final orientation in CellEdgeOrientation.values) {
          await rootBundle.load(windowAssetPath(orientation));
        }
      },
    );

    test('given a horizontal area edge, then the catalog texture is used', () {
      expect(
        windowAssetPath(CellEdgeOrientation.horizontal),
        objectAssetPath(ObjectType.window.defaultVariant),
      );
    });

    test(
      'given a vertical area edge, then another texture than for a horizontal '
      'area edge is used',
      () {
        expect(
          windowAssetPath(CellEdgeOrientation.vertical),
          isNot(windowAssetPath(CellEdgeOrientation.horizontal)),
        );
      },
    );
  });
}
