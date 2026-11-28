import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';

const _anton = Character(
  id: 0,
  name: 'Anton',
  gender: Gender.man,
  avatar: Avatar.standard,
  isVictim: false,
);
const _bianka = Character(
  id: 1,
  name: 'Bianka',
  gender: Gender.woman,
  avatar: Avatar.standard,
  isVictim: false,
);
const _chris = Character(
  id: 2,
  name: 'Chris',
  gender: Gender.man,
  avatar: Avatar.standard,
  isVictim: true,
);

void main() {
  group('formatCharacterName', () {
    test('given a man without conditions, then the pronoun is shown in '
        'parentheses', () {
      expect(formatCharacterName(_anton), 'Anton (Er)');
    });

    test('given a woman without conditions, then the pronoun is shown in '
        'parentheses', () {
      expect(formatCharacterName(_bianka), 'Bianka (Sie)');
    });

    test('given a person with conditions, then the name is plain', () {
      final withClue = _anton.copyWith(
        clue: const Clue([InRowCondition(row: 0, isNegated: false)]),
      );

      expect(formatCharacterName(withClue), 'Anton');
    });

    test('given the victim, then the name is plain', () {
      expect(formatCharacterName(_chris), 'Chris');
    });
  });
}
