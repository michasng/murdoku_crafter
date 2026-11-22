import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';

const _bianka = Character(
  id: 1,
  name: 'Bianka',
  avatar: Avatar.standard,
  isVictim: false,
);
const _chris = Character(
  id: 2,
  name: 'Chris',
  avatar: Avatar.standard,
  isVictim: true,
);
const _characters = [_bianka, _chris];

void main() {
  group('formatClue', () {
    String format(Clue clue) => formatClue(clue, characters: _characters);

    test('given beside clues, then the dative article fits the object', () {
      expect(
        format(
          const BesideClue(objectType: ObjectType.plant, isOnlyPerson: false),
        ),
        'Neben einer Pflanze',
      );
      expect(
        format(
          const BesideClue(objectType: ObjectType.table, isOnlyPerson: false),
        ),
        'Neben einem Tisch',
      );
      expect(
        format(
          const BesideClue(objectType: ObjectType.shelf, isOnlyPerson: false),
        ),
        'Neben einem Regal',
      );
    });

    test('given an only-person beside clue, then it starts with '
        '"Einzige Person"', () {
      expect(
        format(
          const BesideClue(objectType: ObjectType.plant, isOnlyPerson: true),
        ),
        'Einzige Person neben einer Pflanze',
      );
    });

    test('given on clues, then the dative article fits the object', () {
      expect(
        format(OnClue(objectType: ObjectType.chair, isOnlyPerson: false)),
        'Auf einem Stuhl',
      );
      expect(
        format(OnClue(objectType: ObjectType.carpet, isOnlyPerson: true)),
        'Einzige Person auf einem Teppich',
      );
    });

    test('given direction clues, then they name the referenced character', () {
      expect(
        format(
          const DirectionClue(
            direction: CardinalDirection.north,
            characterId: 1,
            isOnlyPerson: false,
          ),
        ),
        'Nördlich von Bianka',
      );
      expect(
        format(
          const DirectionClue(
            direction: CardinalDirection.south,
            characterId: 2,
            isOnlyPerson: false,
          ),
        ),
        'Südlich von Chris',
      );
      expect(
        format(
          const DirectionClue(
            direction: CardinalDirection.west,
            characterId: 1,
            isOnlyPerson: false,
          ),
        ),
        'Westlich von Bianka',
      );
      expect(
        format(
          const DirectionClue(
            direction: CardinalDirection.east,
            characterId: 1,
            isOnlyPerson: true,
          ),
        ),
        'Einzige Person östlich von Bianka',
      );
    });

    test('given row and column clues, then they count from one', () {
      expect(format(const InRowClue(row: 2)), 'In Zeile 3');
      expect(format(const InColumnClue(column: 0)), 'In Spalte 1');
    });

    test('given alone clues, then they read "Allein"', () {
      expect(format(const AloneClue()), 'Allein');
      expect(format(const AloneWithClue(characterId: 2)), 'Allein mit Chris');
    });

    test('given a clue about an unknown character, then it shows "?"', () {
      expect(format(const AloneWithClue(characterId: 9)), 'Allein mit ?');
    });
  });
}
