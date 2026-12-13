import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

import '../random_stub.dart';
import 'name_source_fake.dart';

void main() {
  group('CharacterNameGenerator', () {
    const nameSource = NameSourceFake();
    const initials = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K'];

    test(
      'when persons are picked for suspects A to K and the victim, then each '
      'name has its initial and fits its gender',
      () {
        final generator = CharacterNameGenerator(
          random: Random(1),
          nameSource: nameSource,
        );

        final identitiesByInitial = {
          for (final initial in [...initials, 'O'])
            initial: generator.pickPerson(initial),
        };

        for (final MapEntry(key: initial, value: identity)
            in identitiesByInitial.entries) {
          expect(identity.name, startsWith(initial), reason: initial);
          expect(
            nameSource.namesFor(initial, identity.gender),
            contains(identity.name),
            reason: initial,
          );
        }
      },
    );

    test(
      'given different random values, then different persons are picked',
      () {
        final first = CharacterNameGenerator(
          random: RandomStub(0),
          nameSource: nameSource,
        ).pickPerson('A');
        final second = CharacterNameGenerator(
          random: RandomStub(1),
          nameSource: nameSource,
        ).pickPerson('A');

        expect(first, isNot(second));
      },
    );

    test(
      'given many random values, then persons of both genders are picked',
      () {
        final genders = {
          for (var seed = 1; seed <= 20; seed++)
            CharacterNameGenerator(
              random: Random(seed),
              nameSource: nameSource,
            ).pickPerson('A').gender,
        };

        expect(genders, {Gender.man, Gender.woman});
      },
    );

    test('given a deterministic random value, then the picked identity comes '
        'from the pool', () {
      final generator = CharacterNameGenerator(
        random: RandomStub(0),
        nameSource: nameSource,
      );

      expect(generator.pickPerson('A'), (gender: Gender.man, name: 'Anton'));
    });

    group('when a person is re-rolled', () {
      for (final seed in [1, 2, 3, 4, 5]) {
        test('with seed $seed, then the gender flips and the name fits it and '
            'keeps the initial', () {
          final generator = CharacterNameGenerator(
            random: Random(seed),
            nameSource: nameSource,
          );

          final identity = generator.pickOtherPerson('Anton', Gender.man);

          expect(identity.gender, Gender.woman);
          expect(identity.name, startsWith('A'));
          expect(
            nameSource.namesFor('A', Gender.woman),
            contains(identity.name),
          );
        });
      }

      test(
        'given a deterministic random value, then the flipped identity comes '
        'from the pool',
        () {
          final generator = CharacterNameGenerator(
            random: RandomStub(0),
            nameSource: nameSource,
          );

          final identity = generator.pickOtherPerson('Anton', Gender.man);

          expect(identity, (gender: Gender.woman, name: 'Anna'));
        },
      );
    });

    group('when a person without names of the other gender is re-rolled', () {
      for (final name in ['', 'Zacharias']) {
        test('given "$name", then the identity is kept', () {
          final generator = CharacterNameGenerator(
            random: Random(1),
            nameSource: nameSource,
          );

          expect(generator.pickOtherPerson(name, Gender.man), (
            gender: Gender.man,
            name: name,
          ));
        });
      }
    });

    test('given an initial without names, then picking fails', () {
      final generator = CharacterNameGenerator(
        random: Random(1),
        nameSource: nameSource,
      );

      expect(() => generator.pickPerson('Z'), throwsArgumentError);
    });
  });
}
