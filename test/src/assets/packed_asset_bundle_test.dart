import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/assets/packed_asset_bundle.dart';

import 'memory_asset_bundle_fake.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PackedAssetBundle', () {
    late MemoryAssetBundleFake fallback;
    late PackedAssetBundle bundle;

    setUp(() {
      fallback = MemoryAssetBundleFake({
        'AssetManifest.bin': Uint8List.fromList([10, 20, 30]),
        'assets/fonts/Nunito-Regular.ttf': Uint8List.fromList([40, 50]),
      });
      bundle = PackedAssetBundle(
        entries: {
          'assets/names/a_f.txt': Uint8List.fromList(utf8.encode('Alice\nBob')),
          'assets/rooms/sand.png': Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]),
        },
        fallback: fallback,
      );
    });

    group('given a key present in the packed archive', () {
      test('loads bytes from memory without querying fallback', () async {
        final data = await bundle.load('assets/rooms/sand.png');

        expect(
          data.buffer.asUint8List(),
          Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]),
        );
        expect(fallback.requestedKeys, isEmpty);
      });

      test('loads string from memory without querying fallback', () async {
        final text = await bundle.loadString('assets/names/a_f.txt');

        expect(text, 'Alice\nBob');
        expect(fallback.requestedKeys, isEmpty);
      });

      test(
        'loads immutable buffer from memory without querying fallback',
        () async {
          final buffer = await bundle.loadBuffer('assets/rooms/sand.png');

          expect(buffer.length, 4);
          buffer.dispose();
          expect(fallback.requestedKeys, isEmpty);
        },
      );
    });

    group('given a percent-encoded key for a non-ASCII packed entry', () {
      setUp(() {
        bundle = PackedAssetBundle(
          entries: {
            'assets/persons/krümelmonster.png': Uint8List.fromList([1, 2, 3]),
          },
          fallback: fallback,
        );
      });

      test('loads the decoded entry without querying fallback', () async {
        final data = await bundle.load('assets/persons/kr%C3%BCmelmonster.png');

        expect(data.buffer.asUint8List(), Uint8List.fromList([1, 2, 3]));
        expect(fallback.requestedKeys, isEmpty);
      });
    });

    group('given a key under a packed directory missing from the archive', () {
      test('throws instead of querying fallback', () async {
        await expectLater(
          bundle.load('assets/persons/unknown.png'),
          throwsA(
            isA<FlutterError>().having(
              (error) => error.message,
              'message',
              'Asset "assets/persons/unknown.png" is missing from the packed archive.',
            ),
          ),
        );
        expect(fallback.requestedKeys, isEmpty);
      });
    });

    group('given a key not in the packed archive', () {
      test('delegates load to fallback bundle', () async {
        final data = await bundle.load('AssetManifest.bin');

        expect(data.buffer.asUint8List(), Uint8List.fromList([10, 20, 30]));
        expect(fallback.requestedKeys, ['AssetManifest.bin']);
      });

      test('delegates loadBuffer to fallback bundle', () async {
        final buffer = await bundle.loadBuffer(
          'assets/fonts/Nunito-Regular.ttf',
        );

        expect(buffer.length, 2);
        buffer.dispose();
        expect(fallback.requestedKeys, ['assets/fonts/Nunito-Regular.ttf']);
      });
    });
  });
}
