import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/sha256_hex.dart';

void main() {
  group('sha256Hex', () {
    const vectors = [
      (
        description: 'empty input',
        input: '',
        expected:
            'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      ),
      (
        description: 'short single-block message',
        input: 'abc',
        expected:
            'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      ),
      (
        description: '56-byte message requiring a second padding block',
        input: 'abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq',
        expected:
            '248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1',
      ),
    ];

    for (final vector in vectors) {
      test('computes the expected digest for ${vector.description}', () {
        expect(sha256Hex(utf8.encode(vector.input)), vector.expected);
      });
    }
  });
}
