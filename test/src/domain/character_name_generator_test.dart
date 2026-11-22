import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';

import '../random_stub.dart';

void main() {
  group('CharacterNameGenerator', () {
    const initials = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K'];

    test(
      'when names are picked for suspects A to K, then each has its initial',
      () {
        final generator = CharacterNameGenerator(Random(1));

        final names = initials.map((initial) => generator.pickName(initial));

        expect(names.map((name) => name[0]), initials);
      },
    );

    test('when a name is picked for the victim, then it starts with O', () {
      final generator = CharacterNameGenerator(Random(1));

      expect(generator.pickName('O'), startsWith('O'));
    });

    test('given different random values, then different names are picked', () {
      final first = CharacterNameGenerator(RandomStub(0)).pickName('A');
      final second = CharacterNameGenerator(RandomStub(1)).pickName('A');

      expect(first, isNot(second));
    });

    test(
      'given many random values, then about ten names are picked per initial',
      () {
        for (final initial in [...initials, 'O']) {
          final names = {
            for (var value = 0; value < 20; value++)
              CharacterNameGenerator(RandomStub(value)).pickName(initial),
          };

          expect(names.length, greaterThanOrEqualTo(8), reason: initial);
        }
      },
    );

    group('when a name is re-rolled', () {
      for (final seed in [1, 2, 3, 4, 5]) {
        test(
          'with seed $seed, then another name with its initial is picked',
          () {
            final generator = CharacterNameGenerator(Random(seed));

            final name = generator.pickOtherName('Anton');

            expect(name, startsWith('A'));
            expect(name, isNot('Anton'));
          },
        );
      }
    });

    group('when a name without alternatives is re-rolled', () {
      for (final name in ['', 'Zacharias']) {
        test('given "$name", then it is kept', () {
          final generator = CharacterNameGenerator(Random(1));

          expect(generator.pickOtherName(name), name);
        });
      }
    });

    test('given an initial without names, then it fails', () {
      final generator = CharacterNameGenerator(Random(1));

      expect(() => generator.pickName('Z'), throwsArgumentError);
    });
  });
}
