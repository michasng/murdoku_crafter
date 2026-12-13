import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

import '../random_stub.dart';

void main() {
  group('generateRandomPuzzleId', () {
    test('given different random values, then the IDs differ', () {
      final first = generateRandomPuzzleId(RandomStub(1));
      final second = generateRandomPuzzleId(RandomStub(2));

      expect(first, isNot(second));
    });

    test('when called repeatedly, then every ID is new', () {
      final random = Random(7);

      final ids = {
        for (var i = 0; i < 1000; i++) generateRandomPuzzleId(random),
      };

      expect(ids, hasLength(1000));
    });
  });
}
