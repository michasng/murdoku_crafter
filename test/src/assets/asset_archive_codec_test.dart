import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/assets/asset_archive_codec.dart';

void main() {
  group('AssetArchiveCodec', () {
    const codec = AssetArchiveCodec();

    group('given an empty map', () {
      test('encodes magic header, version 1, and zero entry count', () {
        final encoded = codec.encode(const {});

        expect(
          encoded,
          Uint8List.fromList([0x4D, 0x50, 0x41, 0x4B, 1, 0, 0, 0, 0]),
        );
      });

      test('decodes back to an empty map', () {
        final encoded = codec.encode(const {});

        final decoded = codec.decode(encoded);

        expect(decoded, isEmpty);
      });
    });

    group('given multiple text and binary entries', () {
      test('round-trips keys and payloads with exact byte fidelity', () {
        final textBytes = Uint8List.fromList(utf8.encode('Alice\nBob\n'));
        final binaryBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x00]);
        final emptyBytes = Uint8List(0);
        final entries = {
          'assets/areas/sand.png': binaryBytes,
          'assets/names/a_f.txt': textBytes,
          'assets/reveal/empty.bin': emptyBytes,
          'assets/areas/küche.png': Uint8List.fromList([1, 2, 3]),
        };

        final decoded = codec.decode(codec.encode(entries));

        expect(decoded.keys, unorderedEquals(entries.keys));
        for (final entry in entries.entries) {
          expect(decoded[entry.key], entry.value);
          expect(decoded[entry.key]?.buffer.lengthInBytes, entry.value.length);
        }
      });

      test(
        'encodes entries deterministically regardless of insertion order',
        () {
          final first = codec.encode({
            'b.txt': Uint8List.fromList([2]),
            'a.txt': Uint8List.fromList([1]),
          });
          final second = codec.encode({
            'a.txt': Uint8List.fromList([1]),
            'b.txt': Uint8List.fromList([2]),
          });

          expect(first, second);
        },
      );
    });

    group('given malformed archive bytes', () {
      final invalidCases = <(String, Uint8List)>[
        ('empty input', Uint8List(0)),
        ('truncated header', Uint8List.fromList([0x4D, 0x50, 0x41, 0x4B, 1])),
        (
          'invalid magic bytes',
          Uint8List.fromList([0x00, 0x50, 0x41, 0x4B, 1, 0, 0, 0, 0]),
        ),
        (
          'unsupported version',
          Uint8List.fromList([0x4D, 0x50, 0x41, 0x4B, 2, 0, 0, 0, 0]),
        ),
        (
          'truncated entry count payload',
          Uint8List.fromList([0x4D, 0x50, 0x41, 0x4B, 1, 0, 0, 0, 1]),
        ),
        (
          'truncated key bytes',
          Uint8List.fromList([
            0x4D,
            0x50,
            0x41,
            0x4B,
            1,
            0,
            0,
            0,
            1,
            0,
            0,
            0,
            5,
            0x61,
            0x62,
          ]),
        ),
        (
          'invalid UTF-8 in key',
          Uint8List.fromList([
            0x4D,
            0x50,
            0x41,
            0x4B,
            1,
            0,
            0,
            0,
            1,
            0,
            0,
            0,
            2,
            0xFF,
            0xFE,
            0,
            0,
            0,
            0,
          ]),
        ),
        (
          'truncated payload bytes',
          Uint8List.fromList([
            0x4D,
            0x50,
            0x41,
            0x4B,
            1,
            0,
            0,
            0,
            1,
            0,
            0,
            0,
            1,
            0x61,
            0,
            0,
            0,
            4,
            1,
            2,
          ]),
        ),
        (
          'unexpected trailing bytes',
          Uint8List.fromList([0x4D, 0x50, 0x41, 0x4B, 1, 0, 0, 0, 0, 0x99]),
        ),
        (
          'duplicate keys',
          Uint8List.fromList([
            0x4D,
            0x50,
            0x41,
            0x4B,
            1,
            0,
            0,
            0,
            2,
            0,
            0,
            0,
            1,
            0x61,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            1,
            0x61,
            0,
            0,
            0,
            0,
          ]),
        ),
      ];

      for (final (label, bytes) in invalidCases) {
        test('throws FormatException for $label', () {
          expect(() => codec.decode(bytes), throwsFormatException);
        });
      }
    });
  });
}
