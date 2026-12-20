import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/assets/asset_archive_codec.dart';
import 'package:murdoku_crafter/src/assets/packed_asset_directories.dart';

import '../../tool/pack_web_assets.dart';

void main() {
  group('packWebAssets', () {
    const codec = AssetArchiveCodec();
    late Directory buildDirectory;

    setUp(() {
      buildDirectory = Directory.systemTemp.createTempSync(
        'pack_web_assets_test_',
      );
    });

    tearDown(() {
      if (buildDirectory.existsSync()) {
        buildDirectory.deleteSync(recursive: true);
      }
    });

    test('stores percent-encoded file names under their decoded keys', () {
      _writeFile(
        buildDirectory,
        'assets/assets/persons/kr%C3%BCmelmonster.png',
        [1, 2],
      );

      final result = packWebAssets(buildDirectory);

      final decoded = codec.decode(result.archiveFile.readAsBytesSync());
      expect(decoded.keys, ['assets/persons/krümelmonster.png']);
    });

    test(
      'packs target asset directories into assets.pak and removes packed files',
      () {
        _writeFile(buildDirectory, 'assets/AssetManifest.bin', [1, 2, 3]);
        _writeFile(buildDirectory, 'assets/assets/fonts/Nunito.ttf', [4, 5]);
        _writeFile(
          buildDirectory,
          'assets/assets/names/a_f.txt',
          utf8.encode('Alice\n'),
        );
        _writeFile(buildDirectory, 'assets/assets/rooms/sand.png', [10, 11]);
        _writeFile(buildDirectory, 'assets/assets/persons/steve.png', [12, 13]);
        _writeFile(buildDirectory, 'assets/assets/objects/nested/chest.png', [
          14,
          15,
        ]);
        _writeFile(buildDirectory, 'assets/assets/reveal/hint.svg', [16, 17]);

        final result = packWebAssets(buildDirectory);

        expect(result.entryCount, 5);
        expect(result.archiveFile.existsSync(), isTrue);

        final decoded = codec.decode(result.archiveFile.readAsBytesSync());
        expect(
          decoded.keys,
          unorderedEquals([
            'assets/names/a_f.txt',
            'assets/rooms/sand.png',
            'assets/persons/steve.png',
            'assets/objects/nested/chest.png',
            'assets/reveal/hint.svg',
          ]),
        );
        expect(
          decoded['assets/names/a_f.txt'],
          Uint8List.fromList(utf8.encode('Alice\n')),
        );
        expect(decoded['assets/rooms/sand.png'], Uint8List.fromList([10, 11]));
        expect(
          decoded['assets/objects/nested/chest.png'],
          Uint8List.fromList([14, 15]),
        );

        for (final dirName in packedAssetDirectories) {
          expect(
            Directory('${buildDirectory.path}/assets/assets/$dirName')
                .existsSync(),
            isFalse,
          );
        }
        expect(
          File('${buildDirectory.path}/assets/AssetManifest.bin').existsSync(),
          isTrue,
        );
        expect(
          File('${buildDirectory.path}/assets/assets/fonts/Nunito.ttf')
              .existsSync(),
          isTrue,
        );
      },
    );

    test('handles missing asset subdirectories without failing', () {
      _writeFile(buildDirectory, 'assets/assets/names/a_f.txt', [65]);

      final result = packWebAssets(buildDirectory);

      expect(result.entryCount, 1);
      final decoded = codec.decode(result.archiveFile.readAsBytesSync());
      expect(decoded, {
        'assets/names/a_f.txt': Uint8List.fromList([65]),
      });
    });
  });
}

void _writeFile(Directory root, String relativePath, List<int> bytes) {
  final file = File('${root.path}/$relativePath');
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes);
}
