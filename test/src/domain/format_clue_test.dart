import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

Clue _clue(Condition condition) => Clue([condition]);

void main() {
  group('formatClue', () {
    const anton = Character(
      id: 0,
      name: 'Anton',
      gender: Gender.man,
      skin: Skin.defaultSkin,
      isVictim: false,
    );
    const bianka = Character(
      id: 1,
      name: 'Bianka',
      gender: Gender.woman,
      skin: Skin.defaultSkin,
      isVictim: false,
    );
    const chris = Character(
      id: 2,
      name: 'Chris',
      gender: Gender.man,
      skin: Skin.defaultSkin,
      isVictim: true,
    );
    const characters = [anton, bianka, chris];

    String format(Clue clue, {Character owner = anton}) =>
        formatClueAsText(clue, owner: owner, characters: characters);

    test('given a clue without conditions, then there is no hint', () {
      expect(format(Clue.none), 'Kein Hinweis');
    });

    test('given the victim clue of a man, then key terms are bold', () {
      expect(
        formatClue(Clue.victim, owner: chris, characters: characters),
        const [
          TextSegment.plain('Er war '),
          TextSegment.bold('allein'),
          TextSegment.plain(' mit der '),
          TextSegment.bold('Person'),
          TextSegment.plain(', die den Mord begangen hat.'),
        ],
      );
    });

    test('given the victim clue of a woman, then she is the subject', () {
      const eva = Character(
        id: 3,
        name: 'Eva',
        gender: Gender.woman,
        skin: Skin.defaultSkin,
        isVictim: true,
      );

      expect(
        format(Clue.victim, owner: eva),
        'Sie war allein mit der Person, die den Mord begangen hat.',
      );
    });

    test('given a woman, then her sentences start with "Sie war"', () {
      expect(
        format(
          _clue(const InRowCondition(row: 2, isNegated: false)),
          owner: bianka,
        ),
        'Sie war in Zeile 3.',
      );
      expect(
        format(
          _clue(
            ColumnWithCondition(
              objectTypes: {ObjectType.flower},
              isUnique: true,
              isNegated: false,
            ),
          ),
          owner: bianka,
        ),
        'Sie war die einzige Person in einer Spalte mit einer Blume.',
      );
    });

    test('given a unique negated on condition, then key terms are bold', () {
      final clue = _clue(
        OnCondition(
          objectTypes: {ObjectType.flower},
          isUnique: true,
          isNegated: true,
        ),
      );

      expect(formatClue(clue, owner: anton, characters: characters), [
        const TextSegment.plain('Er war die '),
        const TextSegment.bold('einzige'),
        const TextSegment.plain(' Person '),
        const TextSegment.bold('nicht'),
        const TextSegment.plain(' auf einer '),
        TextSegment.bold(ObjectType.flower.germanNoun),
        const TextSegment.plain('.'),
      ]);
    });

    test('given beside conditions, then several objects are joined', () {
      final clue = _clue(
        BesideCondition(
          objectTypes: {ObjectType.cactus, ObjectType.craftingTable},
          isUnique: false,
          isNegated: false,
        ),
      );

      expect(format(clue), 'Er war neben einem Kaktus und einer Werkbank.');
    });

    test('given row and column conditions, then they read as in the spec', () {
      expect(
        format(
          _clue(
            RowWithCondition(
              objectTypes: {ObjectType.cactus, ObjectType.craftingTable},
              isUnique: false,
              isNegated: false,
            ),
          ),
        ),
        'Er war in einer Zeile mit einem Kaktus und einer Werkbank.',
      );
      expect(
        format(
          _clue(
            ColumnWithCondition(
              objectTypes: {ObjectType.flower},
              isUnique: true,
              isNegated: false,
            ),
          ),
        ),
        'Er war die einzige Person in einer Spalte mit einer Blume.',
      );
      expect(
        format(
          _clue(
            RowWithCondition(
              objectTypes: {ObjectType.cactus, ObjectType.craftingTable},
              isUnique: true,
              isNegated: true,
            ),
          ),
        ),
        'Er war die einzige Person nicht in einer Zeile mit einem Kaktus oder '
        'einer Werkbank.',
      );
    });

    test('given with objects conditions, then the room is described', () {
      expect(
        format(
          _clue(
            WithObjectsCondition(
              objectTypes: {ObjectType.cactus, ObjectType.craftingTable},
              isUnique: false,
              isNegated: false,
            ),
          ),
        ),
        'Er war in einem Raum mit einem Kaktus und einer Werkbank.',
      );
      expect(
        format(
          _clue(
            WithObjectsCondition(
              objectTypes: {ObjectType.cactus, ObjectType.craftingTable},
              isUnique: true,
              isNegated: true,
            ),
          ),
        ),
        'Er war die einzige Person nicht in einem Raum mit einem Kaktus '
        'oder einer Werkbank.',
      );
    });

    test('given negated multiple selections, then they read "oder"', () {
      expect(
        format(
          _clue(
            BesideCondition(
              objectTypes: {ObjectType.cactus, ObjectType.craftingTable},
              isUnique: true,
              isNegated: true,
            ),
          ),
        ),
        'Er war die einzige Person nicht neben einem Kaktus oder einer Werkbank.',
      );
      expect(
        format(
          _clue(
            const AloneWithCondition(
              persons: [NamedPerson(1), NamedPerson(2)],
              isNegated: true,
            ),
          ),
        ),
        'Er war nicht allein mit Bianka oder Chris.',
      );
      expect(
        format(
          _clue(
            OnCondition(
              objectTypes: {ObjectType.flower, ObjectType.rail},
              isUnique: false,
              isNegated: true,
            ),
          ),
        ),
        'Er war nicht auf einer Blume oder einer Schiene.',
      );
    });

    test('given direction conditions, then they name the character', () {
      expect(
        format(
          _clue(
            const DirectionCondition(
              directions: {CardinalDirection.north},
              person: NamedPerson(1),
              isUnique: false,
            ),
          ),
        ),
        'Er war nördlich von Bianka.',
      );
      expect(
        format(
          _clue(
            const DirectionCondition(
              directions: {CardinalDirection.east},
              person: NamedPerson(2),
              isUnique: true,
            ),
          ),
        ),
        'Er war die einzige Person östlich von Chris.',
      );
    });

    test('given a suspect reference, then "Verdächtigen" is bold', () {
      expect(
        formatClue(
          _clue(
            const AloneWithCondition(persons: [AnySuspect()], isNegated: false),
          ),
          owner: anton,
          characters: characters,
        ),
        contains(const TextSegment.bold('Verdächtigen')),
      );
    });

    test('given a suspect reference, then it reads "einem Verdächtigen"', () {
      expect(
        format(
          _clue(
            const DirectionCondition(
              directions: {CardinalDirection.south},
              person: AnySuspect(),
              isUnique: true,
            ),
          ),
        ),
        'Er war die einzige Person südlich von einem Verdächtigen.',
      );
      expect(
        format(
          _clue(
            const AloneWithCondition(persons: [AnySuspect()], isNegated: true),
          ),
        ),
        'Er war nicht allein mit einem Verdächtigen.',
      );
    });

    test('given gender references, then they read "einem Mann" and "einer '
        'Frau"', () {
      expect(
        format(
          _clue(
            const AloneWithCondition(
              persons: [AnyPersonOfGender(Gender.man)],
              isNegated: false,
            ),
          ),
        ),
        'Er war allein mit einem Mann.',
      );
      expect(
        format(
          _clue(
            const AloneWithCondition(
              persons: [AnyPersonOfGender(Gender.woman)],
              isNegated: false,
            ),
          ),
          owner: bianka,
        ),
        'Sie war allein mit einer Frau.',
      );
      expect(
        format(
          _clue(
            const AloneWithCondition(
              persons: [AnyPersonOfGender(Gender.man)],
              isNegated: true,
            ),
          ),
        ),
        'Er war nicht allein mit einem Mann.',
      );
      expect(
        format(
          _clue(
            const DirectionCondition(
              directions: {CardinalDirection.north},
              person: AnyPersonOfGender(Gender.man),
              isUnique: false,
            ),
          ),
        ),
        'Er war nördlich von einem Mann.',
      );
      expect(
        format(
          _clue(
            const DirectionCondition(
              directions: {CardinalDirection.south},
              person: AnyPersonOfGender(Gender.woman),
              isUnique: true,
            ),
          ),
        ),
        'Er war die einzige Person südlich von einer Frau.',
      );
    });

    test('given area edge and area corner conditions, then they read as in the spec', () {
      expect(
        format(
          _clue(const AtAreaEdgeCondition(isUnique: true, isNegated: true)),
        ),
        'Er war die einzige Person nicht an einer Wand.',
      );
      expect(
        format(
          _clue(const InAreaCornerCondition(isUnique: false, isNegated: false)),
        ),
        'Er war in einer Ecke.',
      );
    });

    test('given combined directions, then they read as one adverb', () {
      for (final (directions, adverb) in [
        ({CardinalDirection.north, CardinalDirection.east}, 'nordöstlich'),
        ({CardinalDirection.west, CardinalDirection.north}, 'nordwestlich'),
        ({CardinalDirection.south, CardinalDirection.east}, 'südöstlich'),
        ({CardinalDirection.south, CardinalDirection.west}, 'südwestlich'),
      ]) {
        expect(
          format(
            _clue(
              DirectionCondition(
                directions: directions,
                person: const NamedPerson(1),
                isUnique: false,
              ),
            ),
          ),
          'Er war $adverb von Bianka.',
        );
      }
    });

    test('given a direction of an object, then it reads with an article', () {
      expect(
        format(
          _clue(
            const DirectionCondition(
              directions: {CardinalDirection.north, CardinalDirection.east},
              objectType: ObjectType.craftingTable,
              isUnique: false,
            ),
          ),
        ),
        'Er war nordöstlich von einer Werkbank.',
      );
    });

    test('given conditions referencing a bed, then they use neuter dative '
        'phrasing', () {
      expect(
        format(
          _clue(
            OnCondition(
              objectTypes: {ObjectType.bed},
              isUnique: false,
              isNegated: false,
            ),
          ),
        ),
        'Er war auf einem Bett.',
      );
      expect(
        format(
          _clue(
            BesideCondition(
              objectTypes: {ObjectType.bed},
              isUnique: false,
              isNegated: false,
            ),
          ),
        ),
        'Er war neben einem Bett.',
      );
      expect(
        format(
          _clue(
            const DirectionCondition(
              directions: {CardinalDirection.north},
              objectType: ObjectType.bed,
              isUnique: false,
            ),
          ),
        ),
        'Er war nördlich von einem Bett.',
      );
      expect(
        format(
          _clue(
            WithObjectsCondition(
              objectTypes: {ObjectType.bed},
              isUnique: false,
              isNegated: false,
            ),
          ),
        ),
        'Er war in einem Raum mit einem Bett.',
      );
      expect(
        format(
          _clue(
            RowWithCondition(
              objectTypes: {ObjectType.bed},
              isUnique: false,
              isNegated: false,
            ),
          ),
        ),
        'Er war in einer Zeile mit einem Bett.',
      );
      expect(
        format(
          _clue(
            ColumnWithCondition(
              objectTypes: {ObjectType.bed},
              isUnique: false,
              isNegated: false,
            ),
          ),
        ),
        'Er war in einer Spalte mit einem Bett.',
      );
    });

    test('given row and column conditions, then they count from one', () {
      expect(
        format(_clue(const InRowCondition(row: 2, isNegated: false))),
        'Er war in Zeile 3.',
      );
      expect(
        format(_clue(const InColumnCondition(column: 0, isNegated: true))),
        'Er war nicht in Spalte 1.',
      );
    });

    test('given alone-with conditions, then they list the persons', () {
      expect(
        format(
          _clue(
            const AloneWithCondition(
              persons: [NamedPerson(1), NamedPerson(2)],
              isNegated: false,
            ),
          ),
        ),
        'Er war allein mit Bianka und Chris.',
      );
      expect(
        format(
          _clue(
            const AloneWithCondition(persons: [AnySuspect()], isNegated: false),
          ),
        ),
        'Er war allein mit einem Verdächtigen.',
      );
    });

    test('given a condition about an unknown character, then it shows "?"', () {
      expect(
        format(
          _clue(
            const AloneWithCondition(
              persons: [NamedPerson(9)],
              isNegated: false,
            ),
          ),
        ),
        'Er war allein mit ?.',
      );
    });

    test('given alone conditions, then they read "allein"', () {
      expect(
        format(
          _clue(
            AloneWithCountCondition(
              count: 0,
              isUnique: false,
              isNegated: false,
            ),
          ),
        ),
        'Er war allein.',
      );
      expect(
        format(
          _clue(
            AloneWithCountCondition(count: 0, isUnique: true, isNegated: false),
          ),
        ),
        'Er war die einzige Person, die allein war.',
      );
    });

    test('given alone with persons conditions, then they name the count', () {
      String formatCount(int count, {bool isNegated = false}) => format(
        _clue(
          AloneWithCountCondition(
            count: count,
            isUnique: false,
            isNegated: isNegated,
          ),
        ),
      );

      expect(formatCount(2), 'Er war allein mit 2 Personen.');
      expect(formatCount(1), 'Er war allein mit 1 Person.');
      expect(
        formatCount(2, isNegated: true),
        'Er war nicht allein mit 2 Personen.',
      );
    });

    test('given several conditions, then each is its own sentence', () {
      expect(
        format(
          const Clue([
            InRowCondition(row: 0, isNegated: false),
            InColumnCondition(column: 1, isNegated: false),
          ]),
        ),
        'Er war in Zeile 1. Er war in Spalte 2.',
      );
    });

    test('given rooms, then each is introduced by its own article', () {
      const kitchen = RoomReference(
        id: 0,
        name: 'Küche',
        gender: GrammaticalGender.feminine,
      );
      const bath = RoomReference(
        id: 1,
        name: 'Bad',
        gender: GrammaticalGender.neuter,
      );
      const cellar = RoomReference(
        id: 2,
        name: 'Keller',
        gender: GrammaticalGender.masculine,
      );

      expect(
        format(
          _clue(
            InRoomCondition(
              rooms: {kitchen, bath},
              isUnique: false,
              isNegated: false,
            ),
          ),
        ),
        'Er war in der Küche oder im Bad.',
      );
      expect(
        format(
          _clue(
            InRoomCondition(rooms: {cellar}, isUnique: true, isNegated: false),
          ),
        ),
        'Er war die einzige Person im Keller.',
      );
      expect(
        format(
          _clue(
            InRoomCondition(
              rooms: {kitchen, bath},
              isUnique: false,
              isNegated: true,
            ),
          ),
        ),
        'Er war nicht in der Küche oder im Bad.',
      );
      expect(
        format(
          _clue(
            InRoomCondition(
              rooms: {kitchen, bath},
              isUnique: true,
              isNegated: true,
            ),
          ),
        ),
        'Er war die einzige Person nicht in der Küche oder im Bad.',
      );
    });

    test('given a room, then its name is bold', () {
      final clue = _clue(
        InRoomCondition(
          rooms: {
            const RoomReference(
              id: 0,
              name: 'Küche',
              gender: GrammaticalGender.feminine,
            ),
          },
          isUnique: false,
          isNegated: false,
        ),
      );

      expect(formatClue(clue, owner: anton, characters: characters), const [
        TextSegment.plain('Er war in der '),
        TextSegment.bold('Küche'),
        TextSegment.plain('.'),
      ]);
    });
  });
}
