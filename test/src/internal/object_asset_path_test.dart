import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/internal/object_asset_path.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('objectAssetPath', () {
    test('given any object type, then its picture is bundled', () async {
      for (final objectType in ObjectType.values) {
        await rootBundle.load(objectAssetPath(objectType));
      }
    });
  });
}
