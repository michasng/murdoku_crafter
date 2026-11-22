import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';

const _victim = Character(
  id: 1,
  name: 'Bianka',
  avatar: Avatar.standard,
  isVictim: true,
);
const _suspectWithoutClue = Character(
  id: 2,
  name: 'Chris',
  avatar: Avatar.standard,
  isVictim: false,
);
const _suspectWithClue = Character(
  id: 3,
  name: 'Dana',
  avatar: Avatar.standard,
  isVictim: false,
  clue: BesideClue(objectType: ObjectType.plant, isOnlyPerson: false),
);
const _characters = [_victim, _suspectWithoutClue, _suspectWithClue];

void main() {
  group('describeCharacterClue', () {
    String describe(Character character) =>
        describeCharacterClue(character, characters: _characters);

    test('given the victim, then it is alone with the murderer', () {
      expect(describe(_victim), 'Allein mit dem Mörder');
    });

    test('given a suspect without a clue, then there is no hint', () {
      expect(describe(_suspectWithoutClue), 'Kein Hinweis');
    });

    test('given a suspect with a clue, then the clue is formatted', () {
      expect(describe(_suspectWithClue), 'Neben einer Pflanze');
    });
  });
}
