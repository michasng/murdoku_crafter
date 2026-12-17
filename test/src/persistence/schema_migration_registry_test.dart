import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/persistence/index.dart';

void main() {
  group('SchemaMigrationRegistry', () {
    late SchemaMigrationRegistry registry;

    setUp(() {
      registry = SchemaMigrationRegistry(
        latestVersion: 6,
        steps: {
          4: (json) => {...json, 'trail': '${json['trail']}4'},
          5: (json) => {...json, 'trail': '${json['trail']}5'},
        },
      );
    });

    for (final (version, upgradeable) in [
      (3, false),
      (4, true),
      (5, true),
      (6, false),
      (7, false),
    ]) {
      test('given version $version, reports upgradeable: $upgradeable', () {
        expect(registry.supports(version), upgradeable);
      });
    }

    test('given a gap in the steps, then older versions are unsupported', () {
      final gapped = SchemaMigrationRegistry(
        latestVersion: 6,
        steps: {5: (json) => json},
      );

      expect(gapped.supports(4), isFalse);
      expect(gapped.supports(5), isTrue);
    });

    test('when migrating, then steps are chained up to the latest', () {
      final migrated = registry.migrate({'schemaVersion': 4, 'trail': ''});

      expect(migrated, {'schemaVersion': 6, 'trail': '45'});
    });

    test('when migrating an unsupported version, then it throws', () {
      expect(
        () => registry.migrate({'schemaVersion': 3}),
        throwsFormatException,
      );
    });
  });
}
