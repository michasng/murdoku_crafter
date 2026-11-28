import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';

void main() {
  group('Character', () {
    Character characterNamed(String name) => Character(
      id: 0,
      name: name,
      gender: Gender.man,
      avatar: Avatar.values.first,
      isVictim: false,
    );

    test('given a name, then its initial is the first letter', () {
      expect(characterNamed('Anton').initial, 'A');
    });

    test('given an empty name, then its initial is empty', () {
      expect(characterNamed('').initial, '');
    });

    test(
      'given the same character with another gender, then they are unequal',
      () {
        final character = characterNamed('Anton');

        final otherGender = character.copyWith(gender: Gender.woman);

        expect(otherGender, isNot(character));
        expect(otherGender.gender, Gender.woman);
      },
    );

    test(
      'when copied with another name and gender, then only those change',
      () {
        final character = characterNamed('Anton');

        final rerolled = character.copyWith(name: 'Anna', gender: Gender.woman);

        expect(rerolled.name, 'Anna');
        expect(rerolled.gender, Gender.woman);
        expect(rerolled.id, character.id);
        expect(rerolled.avatar, character.avatar);
        expect(rerolled.isVictim, character.isVictim);
        expect(rerolled.clue, character.clue);
      },
    );
  });
}
