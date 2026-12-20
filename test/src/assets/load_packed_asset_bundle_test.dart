import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/assets/index.dart';

import 'memory_asset_bundle_fake.dart';

void main() {
  group('loadPackedAssetBundle', () {
    const codec = AssetArchiveCodec();

    group('given a valid archive in the fallback bundle', () {
      test('returns a PackedAssetBundle serving archived entries', () async {
        final archiveBytes = codec.encode({
          'assets/names/a_f.txt': Uint8List.fromList(utf8.encode('Alice')),
        });
        final fallback = MemoryAssetBundleFake({
          defaultAssetArchiveKey: archiveBytes,
          'AssetManifest.bin': Uint8List.fromList([7, 8]),
        });

        final bundle = await loadPackedAssetBundle(fallback);

        expect(bundle, isA<PackedAssetBundle>());
        expect(await bundle.loadString('assets/names/a_f.txt'), 'Alice');
        expect(fallback.requestedKeys, [defaultAssetArchiveKey]);
        final manifest = await bundle.load('AssetManifest.bin');
        expect(manifest.buffer.asUint8List(), Uint8List.fromList([7, 8]));
      });
    });

    group('given the archive is missing from the fallback bundle', () {
      test('returns the fallback bundle directly', () async {
        final fallback = MemoryAssetBundleFake(const {});

        final bundle = await loadPackedAssetBundle(fallback);

        expect(identical(bundle, fallback), isTrue);
      });
    });

    group('given the archive in the fallback bundle is malformed', () {
      test('returns the fallback bundle directly', () async {
        final fallback = MemoryAssetBundleFake({
          defaultAssetArchiveKey: Uint8List.fromList([1, 2, 3]),
        });

        final bundle = await loadPackedAssetBundle(fallback);

        expect(identical(bundle, fallback), isTrue);
      });
    });
  });
}
