import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

void main() {
  group('formatPersonName', () {
    const anton = Person(
      id: 0,
      name: 'Anton',
      gender: Gender.man,
      skin: Skin.defaultSkin,
      isVictim: false,
    );

    test('given a man without conditions, then the pronoun is shown in '
        'parentheses', () {
      expect(formatPersonName(anton), 'Anton (Er)');
    });

    test('given a woman without conditions, then the pronoun is shown in '
        'parentheses', () {
      const bianka = Person(
        id: 1,
        name: 'Bianka',
        gender: Gender.woman,
        skin: Skin.defaultSkin,
        isVictim: false,
      );

      expect(formatPersonName(bianka), 'Bianka (Sie)');
    });

    test('given a person with conditions, then the name is plain', () {
      final withClue = anton.copyWith(
        clue: const Clue([InRowCondition(row: 0, isNegated: false)]),
      );

      expect(formatPersonName(withClue), 'Anton');
    });

    test('given the victim, then the name is plain', () {
      const chris = Person(
        id: 2,
        name: 'Chris',
        gender: Gender.man,
        skin: Skin.defaultSkin,
        isVictim: true,
      );

      expect(formatPersonName(chris), 'Chris');
    });
  });
}
