import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/persistence/index.dart';

void main() {
  group('PuzzleJsonCodec', () {
    const codec = PuzzleJsonCodec();

    final puzzle = Puzzle(
      id: 'puzzle-1',
      name: 'Villa',
      columnCount: 2,
      rowCount: 2,
      cells: const [
        Cell(areaDefinitionId: 0, objectType: ObjectType.plant),
        Cell(areaDefinitionId: 1, draftCharacterId: 0),
        Cell.empty,
        Cell(areaDefinitionId: 1, objectType: ObjectType.chair),
      ],
      areaDefinitions: const [
        AreaDefinition(id: 0, name: 'Raum', texture: AreaTexture.woodPlanks),
        AreaDefinition(id: 1, name: 'Garten', texture: AreaTexture.grass),
      ],
      characters: [
        Character(
          id: 0,
          name: 'Anton',
          gender: Gender.man,
          avatar: Avatar.standard,
          isVictim: false,
          clue: Clue([
            BesideCondition(
              objectTypes: {ObjectType.plant, ObjectType.table},
              isUnique: true,
              isNegated: false,
            ),
          ]),
        ),
        Character(
          id: 1,
          name: 'Berta',
          gender: Gender.woman,
          avatar: Avatar.standard,
          isVictim: false,
          clue: Clue([
            OnCondition(
              objectTypes: {ObjectType.chair},
              isUnique: false,
              isNegated: true,
            ),
            WithObjectsCondition(
              objectTypes: {ObjectType.table, ObjectType.plant},
              isUnique: true,
              isNegated: true,
            ),
          ]),
        ),
        Character(
          id: 2,
          name: 'Chris',
          gender: Gender.man,
          avatar: Avatar.standard,
          isVictim: false,
          clue: Clue([
            DirectionCondition(
              directions: {CardinalDirection.north, CardinalDirection.east},
              person: NamedPerson(0),
              isUnique: false,
            ),
          ]),
        ),
        Character(
          id: 3,
          name: 'Dora',
          gender: Gender.woman,
          avatar: Avatar.standard,
          isVictim: false,
          clue: Clue([
            InRowCondition(row: 1, isNegated: true),
            DirectionCondition(
              directions: {CardinalDirection.south},
              objectType: ObjectType.plant,
              isUnique: true,
            ),
          ]),
        ),
        Character(
          id: 4,
          name: 'Emil',
          gender: Gender.man,
          avatar: Avatar.standard,
          isVictim: false,
          clue: Clue([
            InColumnCondition(column: 0, isNegated: false),
            DirectionCondition(
              directions: {CardinalDirection.east},
              person: AnySuspect(),
              isUnique: true,
            ),
          ]),
        ),
        Character(
          id: 5,
          name: 'Frieda',
          gender: Gender.woman,
          avatar: Avatar.standard,
          isVictim: false,
          clue: Clue([
            AloneWithCountCondition(count: 2, isUnique: true, isNegated: false),
          ]),
        ),
        Character(
          id: 8,
          name: 'Hanna',
          gender: Gender.woman,
          avatar: Avatar.standard,
          isVictim: false,
          clue: Clue([
            RowWithCondition(
              objectTypes: {ObjectType.plant},
              isUnique: true,
              isNegated: false,
            ),
            ColumnWithCondition(
              objectTypes: {ObjectType.chair, ObjectType.table},
              isUnique: false,
              isNegated: true,
            ),
          ]),
        ),
        Character(
          id: 6,
          name: 'Gustav',
          gender: Gender.man,
          avatar: Avatar.standard,
          isVictim: false,
          clue: Clue([
            AloneWithCondition(
              persons: [NamedPerson(7), AnySuspect()],
              isNegated: true,
            ),
          ]),
        ),
        Character(
          id: 8,
          name: 'Hanna',
          gender: Gender.woman,
          avatar: Avatar.standard,
          isVictim: false,
          clue: Clue([
            AtWallCondition(isUnique: true, isNegated: false),
            InCornerCondition(isUnique: false, isNegated: true),
          ]),
        ),
        Character(
          id: 7,
          name: 'Otto',
          gender: Gender.man,
          avatar: Avatar.standard,
          isVictim: true,
        ),
      ],
      status: PuzzleStatus.valid,
      solution: const Solution({
        0: CellPosition(column: 1, row: 0),
        7: CellPosition(column: 0, row: 1),
      }),
      difficulty: 12,
    );

    test('given a puzzle, when encoded and decoded, then it is unchanged', () {
      final decoded = codec.decode(codec.encode(puzzle));

      expect(decoded, puzzle);
    });

    test('when a puzzle is encoded, then it includes the schema version', () {
      final json = jsonDecode(codec.encode(puzzle));

      expect(json, containsPair('schemaVersion', 3));
    });

    test(
      'given an unsupported schema version, when decoded, then it fails',
      () {
        final json = codec
            .encode(puzzle)
            .replaceFirst('"schemaVersion":3', '"schemaVersion":99');

        expect(() => codec.decode(json), throwsFormatException);
      },
    );

    test(
      'given a valid puzzle without difficulty, when decoded, then it fails',
      () {
        final json = codec.encode(puzzle.copyWith(difficulty: () => null));

        expect(() => codec.decode(json), throwsFormatException);
      },
    );

    test('given a character without a name, when decoded, then it fails', () {
      final json = codec
          .encode(puzzle)
          .replaceFirst('"name":"Anton"', '"name":""');

      expect(() => codec.decode(json), throwsFormatException);
    });

    test('given a character without a gender, when decoded, then it fails', () {
      final json = codec.encode(puzzle).replaceFirst('"gender":"man",', '');

      expect(() => codec.decode(json), throwsFormatException);
    });

    test('given a clue in the old single-object format, when decoded, then it '
        'fails', () {
      final json = codec
          .encode(puzzle)
          .replaceFirst(
            RegExp(r'"clue":\[[^\]]*\]'),
            '"clue":{"type":"alone"}',
          );

      expect(() => codec.decode(json), throwsFormatException);
    });

    test('given an unknown condition type, when decoded, then it fails', () {
      final json = codec
          .encode(puzzle)
          .replaceFirst('"type":"inRow"', '"type":"x"');

      expect(() => codec.decode(json), throwsFormatException);
    });

    test('given a clue repeating a kind of condition, when decoded, then it '
        'fails', () {
      const repeated =
          '"clue":[{"type":"inRow","row":0,"isNegated":false},'
          '{"type":"inRow","row":1,"isNegated":false}]';
      final json = codec
          .encode(puzzle)
          .replaceFirst(RegExp(r'"clue":\[[^\]]*\]'), repeated);

      expect(() => codec.decode(json), throwsFormatException);
    });

    test('when a puzzle is encoded, then the victim stores no condition', () {
      final json = jsonDecode(codec.encode(puzzle));

      expect(json, containsPair('characters', anything));
      final characters =
          (json as Map<String, Object?>)['characters'] as List<Object?>;
      expect(characters.last, containsPair('clue', isEmpty));
    });

    test('given a victim with a stored condition, when decoded, then the '
        'victim keeps the fixed clue', () {
      final json = codec
          .encode(puzzle)
          .replaceFirstMapped(
            RegExp(r'("name":"Otto"[^}]*"clue":)\[\]'),
            (match) =>
                '${match[1]}[{"type":"inRow","row":0,"isNegated":false}]',
          );

      expect(codec.decode(json).characters.last.clue, Clue.victim);
    });

    test('given malformed puzzle JSON, when decoded, then it fails', () {
      expect(() => codec.decode('{"schemaVersion":3}'), throwsFormatException);
      expect(() => codec.decode('not json'), throwsFormatException);
    });

    test('given an in area condition, when encoded and decoded, then it is '
        'unchanged', () {
      final withAreas = puzzle.copyWith(
        characters: [
          Character(
            id: 0,
            name: 'Anton',
            gender: Gender.man,
            avatar: Avatar.standard,
            isVictim: false,
            clue: Clue([
              InAreaCondition(
                areas: {
                  AreaReference(
                    id: 0,
                    name: 'Küche',
                    gender: GrammaticalGender.feminine,
                  ),
                  AreaReference(
                    id: 1,
                    name: 'Bad',
                    gender: GrammaticalGender.neuter,
                  ),
                },
                isUnique: true,
                isNegated: true,
              ),
            ]),
          ),
        ],
      );

      expect(codec.decode(codec.encode(withAreas)), withAreas);
    });

    test('given gender person references, when encoded and decoded, then '
        'they are unchanged', () {
      final withGenderReferences = puzzle.copyWith(
        characters: [
          Character(
            id: 0,
            name: 'Anton',
            gender: Gender.man,
            avatar: Avatar.standard,
            isVictim: false,
            clue: Clue([
              AloneWithCondition(
                persons: [const AnyPersonOfGender(Gender.woman)],
                isNegated: false,
              ),
              DirectionCondition(
                directions: {CardinalDirection.north},
                person: const AnyPersonOfGender(Gender.man),
                isUnique: true,
              ),
            ]),
          ),
        ],
      );

      expect(
        codec.decode(codec.encode(withGenderReferences)),
        withGenderReferences,
      );
    });

    test('given an area definition with a gender, when encoded and decoded, '
        'then the gender is kept', () {
      final withGender = puzzle.copyWith(
        areaDefinitions: const [
          AreaDefinition(
            id: 0,
            name: 'Keller',
            texture: AreaTexture.woodPlanks,
            gender: GrammaticalGender.masculine,
          ),
        ],
      );

      expect(
        codec.decode(codec.encode(withGender)).areaDefinitions.single.gender,
        GrammaticalGender.masculine,
      );
    });
  });
}
