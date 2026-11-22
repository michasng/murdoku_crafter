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
        const Character(
          id: 0,
          name: 'Anton',
          avatar: Avatar.standard,
          isVictim: false,
          clue: BesideClue(objectType: ObjectType.plant, isOnlyPerson: true),
        ),
        Character(
          id: 1,
          name: 'Berta',
          avatar: Avatar.standard,
          isVictim: false,
          clue: OnClue(objectType: ObjectType.chair, isOnlyPerson: false),
        ),
        const Character(
          id: 2,
          name: 'Chris',
          avatar: Avatar.standard,
          isVictim: false,
          clue: DirectionClue(
            direction: CardinalDirection.north,
            characterId: 0,
            isOnlyPerson: false,
          ),
        ),
        const Character(
          id: 3,
          name: 'Dora',
          avatar: Avatar.standard,
          isVictim: false,
          clue: InRowClue(row: 1),
        ),
        const Character(
          id: 4,
          name: 'Emil',
          avatar: Avatar.standard,
          isVictim: false,
          clue: InColumnClue(column: 0),
        ),
        const Character(
          id: 5,
          name: 'Frieda',
          avatar: Avatar.standard,
          isVictim: false,
          clue: AloneClue(),
        ),
        const Character(
          id: 6,
          name: 'Gustav',
          avatar: Avatar.standard,
          isVictim: false,
          clue: AloneWithClue(characterId: 7),
        ),
        const Character(
          id: 7,
          name: 'Otto',
          avatar: Avatar.standard,
          isVictim: true,
        ),
      ],
      status: PuzzleStatus.valid,
      solution: const Solution({
        0: CellPosition(column: 1, row: 0),
        7: CellPosition(column: 0, row: 1),
      }),
    );

    test('given a puzzle, when encoded and decoded, then it is unchanged', () {
      final decoded = codec.decode(codec.encode(puzzle));

      expect(decoded, puzzle);
    });

    test('when a puzzle is encoded, then it includes the schema version', () {
      final json = jsonDecode(codec.encode(puzzle));

      expect(json, containsPair('schemaVersion', 1));
    });

    test(
      'given an unsupported schema version, when decoded, then it fails',
      () {
        final json = codec
            .encode(puzzle)
            .replaceFirst('"schemaVersion":1', '"schemaVersion":99');

        expect(() => codec.decode(json), throwsFormatException);
      },
    );

    test('given a character without a name, when decoded, then it fails', () {
      final json = codec
          .encode(puzzle)
          .replaceFirst('"name":"Anton"', '"name":""');

      expect(() => codec.decode(json), throwsFormatException);
    });

    test('given malformed puzzle JSON, when decoded, then it fails', () {
      expect(() => codec.decode('{"schemaVersion":1}'), throwsFormatException);
      expect(() => codec.decode('not json'), throwsFormatException);
    });
  });
}
