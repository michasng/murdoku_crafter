import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

void main() {
  group('Person', () {
    Person personNamed(String name) => Person(
      id: 0,
      name: name,
      gender: Gender.man,
      skin: Skin.defaultSkin,
      isVictim: false,
    );

    test('given a name, then its initial is the first letter', () {
      expect(personNamed('Anton').initial, 'A');
    });

    test('given an empty name, then its initial is empty', () {
      expect(personNamed('').initial, '');
    });

    test(
      'given the same person with another gender, then they are unequal',
      () {
        final person = personNamed('Anton');

        final otherGender = person.copyWith(gender: Gender.woman);

        expect(otherGender, isNot(person));
        expect(otherGender.gender, Gender.woman);
      },
    );

    test(
      'when copied with another name and gender, then only those change',
      () {
        final person = personNamed('Anton');

        final rerolled = person.copyWith(name: 'Anna', gender: Gender.woman);

        expect(rerolled.name, 'Anna');
        expect(rerolled.gender, Gender.woman);
        expect(rerolled.id, person.id);
        expect(rerolled.skin, person.skin);
        expect(rerolled.isVictim, person.isVictim);
        expect(rerolled.clue, person.clue);
      },
    );
  });
}
