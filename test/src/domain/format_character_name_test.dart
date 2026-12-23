import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

void main() {
  group('formatCharacterName', () {
    const anton = Character(
      id: 0,
      name: 'Anton',
      gender: Gender.man,
      skin: Skin.defaultSkin,
      isVictim: false,
    );

    test('given a man without conditions, then the pronoun is shown in '
        'parentheses', () {
      expect(formatCharacterName(anton), 'Anton (Er)');
    });

    test('given a woman without conditions, then the pronoun is shown in '
        'parentheses', () {
      const bianka = Character(
        id: 1,
        name: 'Bianka',
        gender: Gender.woman,
        skin: Skin.defaultSkin,
        isVictim: false,
      );

      expect(formatCharacterName(bianka), 'Bianka (Sie)');
    });

    test('given a person with conditions, then the name is plain', () {
      final withClue = anton.copyWith(
        clue: const Clue([InRowCondition(row: 0, isNegated: false)]),
      );

      expect(formatCharacterName(withClue), 'Anton');
    });

    test('given the victim, then the name is plain', () {
      const chris = Character(
        id: 2,
        name: 'Chris',
        gender: Gender.man,
        skin: Skin.defaultSkin,
        isVictim: true,
      );

      expect(formatCharacterName(chris), 'Chris');
    });
  });
}
