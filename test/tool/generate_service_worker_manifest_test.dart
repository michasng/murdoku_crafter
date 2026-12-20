import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/generate_service_worker_manifest.dart';

const _swTemplate = '''
const ASSET_MANIFEST = /*__ASSET_MANIFEST__*/;
const CACHE_VERSION = /*__CACHE_VERSION__*/;
''';

void main() {
  group('generateServiceWorkerManifest', () {
    late Directory buildDirectory;

    setUp(() {
      buildDirectory = Directory.systemTemp.createTempSync(
        'sw_manifest_test_',
      );
    });

    tearDown(() {
      if (buildDirectory.existsSync()) {
        buildDirectory.deleteSync(recursive: true);
      }
    });

    test(
      'computes deterministic SHA-256 hashes, excludes sw.js and 404.html, '
      'and injects manifest and version into sw.js',
      () {
        _writeText(buildDirectory, 'sw.js', _swTemplate);
        _writeText(buildDirectory, '404.html', '<html>fallback</html>');
        _writeText(buildDirectory, 'flutter_service_worker.js', '// old');
        _writeText(buildDirectory, '.last_build_id', '12345');
        _writeText(buildDirectory, 'index.html', 'abc');
        _writeBytes(buildDirectory, 'assets/assets/assets.pak', []);

        final result = generateServiceWorkerManifest(buildDirectory);

        expect(result.assetHashes, {
          'assets/assets/assets.pak':
              'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
          'index.html':
              'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
        });
        expect(result.cacheVersion, matches(RegExp(r'^[0-9a-f]{64}$')));

        final updatedSw = result.serviceWorkerFile.readAsStringSync();
        expect(updatedSw, isNot(contains('/*__ASSET_MANIFEST__*/')));
        expect(updatedSw, isNot(contains('/*__CACHE_VERSION__*/')));
        expect(
          updatedSw,
          contains(
            'const ASSET_MANIFEST = ${jsonEncode(result.assetHashes)};',
          ),
        );
        expect(
          updatedSw,
          contains('const CACHE_VERSION = "${result.cacheVersion}";'),
        );
      },
    );

    test(
      'produces a different cacheVersion when any precached file changes',
      () {
        _writeText(buildDirectory, 'sw.js', _swTemplate);
        _writeText(buildDirectory, 'index.html', 'v1');
        final firstResult = generateServiceWorkerManifest(buildDirectory);

        _writeText(buildDirectory, 'sw.js', _swTemplate);
        final repeatedResult = generateServiceWorkerManifest(buildDirectory);
        expect(repeatedResult.cacheVersion, firstResult.cacheVersion);

        _writeText(buildDirectory, 'sw.js', _swTemplate);
        _writeText(buildDirectory, 'index.html', 'v2');
        final secondResult = generateServiceWorkerManifest(buildDirectory);

        expect(secondResult.cacheVersion, isNot(firstResult.cacheVersion));
        expect(
          secondResult.assetHashes['index.html'],
          isNot(firstResult.assetHashes['index.html']),
        );
      },
    );

    test('throws StateError when sw.js does not exist', () {
      _writeText(buildDirectory, 'index.html', 'abc');

      expect(
        () => generateServiceWorkerManifest(buildDirectory),
        throwsStateError,
      );
    });

    test('throws FormatException when placeholders are missing in sw.js', () {
      _writeText(buildDirectory, 'sw.js', 'const ASSET_MANIFEST = {};');
      _writeText(buildDirectory, 'index.html', 'abc');

      expect(
        () => generateServiceWorkerManifest(buildDirectory),
        throwsFormatException,
      );
    });
  });
}

void _writeText(Directory root, String relativePath, String content) {
  _writeBytes(root, relativePath, utf8.encode(content));
}

void _writeBytes(Directory root, String relativePath, List<int> bytes) {
  final file = File('${root.path}/$relativePath');
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes);
}
