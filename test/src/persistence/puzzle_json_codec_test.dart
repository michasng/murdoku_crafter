import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/persistence/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import '../multi_cell_variant_of.dart';

void main() {
  group('PuzzleJsonCodec', () {
    const codec = PuzzleJsonCodec();

    final puzzle = Puzzle(
      id: 'puzzle-1',
      name: 'Villa',
      columnCount: 2,
      rowCount: 2,
      cells: const [
        Cell(
          roomDefinitionId: 0,
          roomId: 0,
          objectType: ObjectType.craftingTable,
        ),
        Cell(roomDefinitionId: 1, roomId: 1, draftCharacterId: 0),
        Cell.empty,
        Cell(roomDefinitionId: 1, roomId: 1, objectType: ObjectType.flower),
      ],
      roomDefinitions: const [
        RoomDefinition(
          id: 0,
          name: 'Raum',
          texture: RoomTexture('bretter_eiche'),
        ),
        RoomDefinition(
          id: 1,
          name: 'Garten',
          texture: RoomTexture('gras_ebene'),
        ),
      ],
      characters: [
        Character(
          id: 0,
          name: 'Anton',
          gender: Gender.man,
          skin: Skin.defaultSkin,
          isVictim: false,
          clue: Clue([
            BesideCondition(
              objectTypes: {ObjectType.craftingTable, ObjectType.cactus},
              isUnique: true,
              isNegated: false,
            ),
          ]),
        ),
        Character(
          id: 1,
          name: 'Berta',
          gender: Gender.woman,
          skin: Skin.defaultSkin,
          isVictim: false,
          clue: Clue([
            OnCondition(
              objectTypes: {ObjectType.flower},
              isUnique: false,
              isNegated: true,
            ),
            WithObjectsCondition(
              objectTypes: {ObjectType.cactus, ObjectType.craftingTable},
              isUnique: true,
              isNegated: true,
            ),
          ]),
        ),
        Character(
          id: 2,
          name: 'Chris',
          gender: Gender.man,
          skin: Skin.defaultSkin,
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
          skin: Skin.defaultSkin,
          isVictim: false,
          clue: Clue([
            InRowCondition(row: 1, isNegated: true),
            DirectionCondition(
              directions: {CardinalDirection.south},
              objectType: ObjectType.craftingTable,
              isUnique: true,
            ),
          ]),
        ),
        Character(
          id: 4,
          name: 'Emil',
          gender: Gender.man,
          skin: Skin.defaultSkin,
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
          skin: Skin.defaultSkin,
          isVictim: false,
          clue: Clue([
            AloneWithCountCondition(count: 2, isUnique: true, isNegated: false),
          ]),
        ),
        Character(
          id: 8,
          name: 'Hanna',
          gender: Gender.woman,
          skin: Skin.defaultSkin,
          isVictim: false,
          clue: Clue([
            RowWithCondition(
              objectTypes: {ObjectType.craftingTable},
              isUnique: true,
              isNegated: false,
            ),
            ColumnWithCondition(
              objectTypes: {ObjectType.flower, ObjectType.cactus},
              isUnique: false,
              isNegated: true,
            ),
          ]),
        ),
        Character(
          id: 6,
          name: 'Gustav',
          gender: Gender.man,
          skin: Skin.defaultSkin,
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
          skin: Skin.defaultSkin,
          isVictim: false,
          clue: Clue([
            AtWallCondition(isUnique: true, isNegated: false),
            InCornerCondition(isUnique: false, isNegated: true),
            InFrontOfCondition(
              objectTypes: const {ObjectType.window},
              isUnique: true,
              isNegated: false,
            ),
          ]),
        ),
        Character(
          id: 7,
          name: 'Otto',
          gender: Gender.man,
          skin: Skin.defaultSkin,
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

      expect(json, containsPair('schemaVersion', 5));
    });

    test(
      'given an unsupported schema version, when decoded, then it fails',
      () {
        final json = codec
            .encode(puzzle)
            .replaceFirst('"schemaVersion":5', '"schemaVersion":99');

        expect(() => codec.decode(json), throwsFormatException);
      },
    );

    test('given a version 3 puzzle, when decoded, then it fails', () {
      final json = codec
          .encode(puzzle)
          .replaceFirst('"schemaVersion":5', '"schemaVersion":3');

      expect(() => codec.decode(json), throwsFormatException);
    });

    test('given an unknown object variant, when decoded, then it fails', () {
      final largeChest = multiCellVariantOf(ObjectType.christmasChest);
      final withLargeChest = puzzle.copyWith(
        cells: [
          Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.christmasChest,
            objectVariant: largeChest,
            objectOrientation: ObjectType.defaultOrientation,
            objectPartIndex: 0,
          ),
          Cell.empty,
          Cell.empty,
          Cell.empty,
        ],
      );
      final json = codec
          .encode(withLargeChest)
          .replaceFirst('"${largeChest.id}"', '"no_such_variant"');

      expect(() => codec.decode(json), throwsFormatException);
    });

    test('given room textures, when round-tripped, then they are kept', () {
      for (final texture in [
        const RoomTexture('wasser'),
        const RoomTexture('bretter_eiche'),
      ]) {
        final textured = puzzle.copyWith(
          roomDefinitions: [
            RoomDefinition(id: 0, name: 'Raum', texture: texture),
            puzzle.roomDefinitions.last,
          ],
        );

        final decoded = codec.decode(codec.encode(textured));

        expect(decoded.roomDefinitions.first.texture, texture);
      }
    });

    test('given a room texture, when encoded, then its file name is used', () {
      final textured = puzzle.copyWith(
        roomDefinitions: [
          const RoomDefinition(
            id: 0,
            name: 'Raum',
            texture: RoomTexture('bruchstein_bemoost'),
          ),
          puzzle.roomDefinitions.last,
        ],
      );

      expect(codec.encode(textured), contains('"bruchstein_bemoost"'));
    });

    test('given a skin, when round-tripped, then it is kept by file name', () {
      final skinned = puzzle.copyWith(
        characters: [
          Character(
            id: 0,
            name: 'Anton',
            gender: Gender.man,
            skin: const Skin('zuri'),
            isVictim: false,
          ),
          ...puzzle.characters.skip(1),
        ],
      );

      final json = codec.encode(skinned);

      expect(json, contains('"zuri"'));
      expect(codec.decode(json).characters.first.skin, const Skin('zuri'));
    });

    test('given a character without a skin, when decoded, then it wears '
        'the default skin', () {
      final json = codec
          .encode(puzzle.copyWith(characters: [puzzle.characters.first]))
          .replaceAll(RegExp(r'"skin":"[^"]*",'), '');

      final decoded = codec.decode(json);

      expect(json, isNot(contains('"skin"')));
      expect(decoded.characters.single.skin, Skin.defaultSkin);
    });

    test(
      'given a texture without image, when decoded, then its name is kept',
      () {
        final json = codec
            .encode(puzzle)
            .replaceFirst('"bretter_eiche"', '"oak_planks"');

        final decoded = codec.decode(json);

        expect(
          decoded.roomDefinitions.first.texture,
          const RoomTexture('oak_planks'),
        );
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
      final json = _decodeJsonObject(codec.encode(puzzle));

      expect(json, containsPair('characters', anything));
      final characters = _jsonList(json['characters']);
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
      expect(() => codec.decode('{"schemaVersion":5}'), throwsFormatException);
      expect(() => codec.decode('not json'), throwsFormatException);
    });

    test('given an in room condition, when encoded and decoded, then it is '
        'unchanged', () {
      final withRooms = puzzle.copyWith(
        characters: [
          Character(
            id: 0,
            name: 'Anton',
            gender: Gender.man,
            skin: Skin.defaultSkin,
            isVictim: false,
            clue: Clue([
              InRoomCondition(
                rooms: {
                  RoomReference(
                    id: 0,
                    name: 'Küche',
                    gender: GrammaticalGender.feminine,
                  ),
                  RoomReference(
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

      expect(codec.decode(codec.encode(withRooms)), withRooms);
    });

    test('given gender person references, when encoded and decoded, then '
        'they are unchanged', () {
      final withGenderReferences = puzzle.copyWith(
        characters: [
          Character(
            id: 0,
            name: 'Anton',
            gender: Gender.man,
            skin: Skin.defaultSkin,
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

    test('given a room definition with a gender, when encoded and decoded, '
        'then the gender is kept', () {
      final withGender = puzzle.copyWith(
        roomDefinitions: const [
          RoomDefinition(
            id: 0,
            name: 'Keller',
            texture: RoomTexture('bretter_eiche'),
            gender: GrammaticalGender.masculine,
          ),
        ],
      );

      expect(
        codec.decode(codec.encode(withGender)).roomDefinitions.single.gender,
        GrammaticalGender.masculine,
      );
    });

    test('given a puzzle with a bed, when encoded and decoded, then placement '
        'metadata round-trips and single-cell objects omit it', () {
      final withBed = puzzle.copyWith(
        cells: const [
          Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 0,
          ),
          Cell(roomDefinitionId: 1, roomId: 1, objectType: ObjectType.flower),
          Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.south,
            objectPartIndex: 1,
          ),
          Cell.empty,
        ],
      );

      final encoded = codec.encode(withBed);
      final decodedMap = _decodeJsonObject(encoded);
      final encodedCells = _jsonList(decodedMap['cells']);
      expect(encodedCells[0], containsPair('orientation', 'south'));
      expect(encodedCells[0], containsPair('partIndex', 0));
      expect(encodedCells[1], isNot(contains('orientation')));
      expect(encodedCells[1], isNot(contains('partIndex')));
      expect(codec.decode(encoded), withBed);
    });

    test('given a puzzle with a large chest, when encoded and decoded, then '
        'variant and placement metadata round-trip', () {
      final largeChest = multiCellVariantOf(ObjectType.christmasChest);
      Cell part(int partIndex) => Cell(
        roomDefinitionId: 0,
        roomId: 0,
        objectType: ObjectType.christmasChest,
        objectVariant: largeChest,
        objectOrientation: ObjectType.defaultOrientation,
        objectPartIndex: partIndex,
      );
      final withLargeChest = puzzle.copyWith(
        cells: [part(0), part(1), Cell.empty, Cell.empty],
      );

      final encoded = codec.encode(withLargeChest);

      expect(codec.decode(encoded), withLargeChest);
    });

    test('given a bed cell missing orientation or partIndex, when decoded, '
        'then it fails', () {
      final missingMetadata = codec
          .encode(puzzle)
          .replaceFirst('"objectType":"craftingTable"', '"objectType":"bed"');
      final missingPartIndex = codec
          .encode(puzzle)
          .replaceFirst(
            '"objectType":"craftingTable"',
            '"objectType":"bed","orientation":"south"',
          );

      expect(() => codec.decode(missingMetadata), throwsFormatException);
      expect(() => codec.decode(missingPartIndex), throwsFormatException);
    });

    test('given a bed cell with invalid orientation or out-of-range partIndex, '
        'when decoded, then it fails', () {
      final invalidOrientation = codec
          .encode(puzzle)
          .replaceFirst(
            '"objectType":"craftingTable"',
            '"objectType":"bed","orientation":"diagonal","partIndex":0',
          );
      final negativePartIndex = codec
          .encode(puzzle)
          .replaceFirst(
            '"objectType":"craftingTable"',
            '"objectType":"bed","orientation":"south","partIndex":-1',
          );
      final tooLargePartIndex = codec
          .encode(puzzle)
          .replaceFirst(
            '"objectType":"craftingTable"',
            '"objectType":"bed","orientation":"south","partIndex":2',
          );

      expect(() => codec.decode(invalidOrientation), throwsFormatException);
      expect(() => codec.decode(negativePartIndex), throwsFormatException);
      expect(() => codec.decode(tooLargePartIndex), throwsFormatException);
    });

    test('given cells with unexpected extra properties, when decoded, then '
        'they are ignored', () {
      final withExtraProperties = codec
          .encode(puzzle)
          .replaceFirst(
            '"objectType":"craftingTable"',
            '"objectType":"craftingTable","orientation":"north","partIndex":0,"extra":1',
          );

      final decoded = codec.decode(withExtraProperties);

      expect(
        decoded.cellAt(const CellPosition(column: 0, row: 0)),
        const Cell(
          roomDefinitionId: 0,
          roomId: 0,
          objectType: ObjectType.craftingTable,
        ),
      );
    });

    test(
      'given an incomplete single-cell bed, when decoded, then it succeeds',
      () {
        final withPartialBed = codec
            .encode(puzzle)
            .replaceFirst(
              '"objectType":"craftingTable"',
              '"objectType":"bed","orientation":"east","partIndex":1',
            );

        final decoded = codec.decode(withPartialBed);

        expect(
          decoded.cellAt(const CellPosition(column: 0, row: 0)),
          const Cell(
            roomDefinitionId: 0,
            roomId: 0,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.east,
            objectPartIndex: 1,
          ),
        );
      },
    );

    test('given a description and palette, when round-tripped, then they are '
        'kept', () {
      final themed = puzzle.copyWith(
        description: 'Ein Mord im Herrenhaus.\nWer war es?',
        palette: () => AppPalette.sageOat,
      );

      expect(codec.decode(codec.encode(themed)), themed);
    });

    test('given a puzzle without description and palette, when decoded, then '
        'they default to empty and unset', () {
      final json = _decodeJsonObject(codec.encode(puzzle))
        ..remove('description')
        ..remove('palette');

      final decoded = codec.decode(jsonEncode(json));

      expect(decoded.description, '');
      expect(decoded.palette, isNull);
    });

    test('given an unknown palette name, when decoded, then the palette is '
        'unset', () {
      final json = _decodeJsonObject(codec.encode(puzzle))
        ..['palette'] = 'neonPink';

      expect(codec.decode(jsonEncode(json)).palette, isNull);
    });

    test('given a puzzle without border objects, when encoded, then '
        'borderObjects is omitted and decodes as empty', () {
      final encoded = codec.encode(puzzle);
      final decodedMap = _decodeJsonObject(encoded);

      expect(decodedMap, isNot(contains('borderObjects')));
      expect(codec.decode(encoded).borderObjects, isEmpty);
    });

    test('given a puzzle with horizontal and vertical border objects, when '
        'encoded and decoded, then they round-trip with canonical fields', () {
      final withBorders = puzzle.copyWith(
        borderObjects: {
          const BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 0):
              ObjectType.window,
          const BorderEdge.vertical(nextColumnIndex: 1, rowIndex: 0):
              ObjectType.window,
        },
      );

      final encoded = codec.encode(withBorders);
      final decodedMap = _decodeJsonObject(encoded);
      expect(decodedMap, containsPair('schemaVersion', 5));
      expect(
        decodedMap['borderObjects'],
        unorderedEquals([
          {
            'orientation': 'horizontal',
            'columnIndex': 0,
            'nextRowIndex': 0,
            'objectType': 'window',
          },
          {
            'orientation': 'vertical',
            'nextColumnIndex': 1,
            'rowIndex': 0,
            'objectType': 'window',
          },
        ]),
      );
      expect(codec.decode(encoded), withBorders);
    });

    test('given border objects with unexpected extra fields, when decoded, '
        'then extra fields are ignored', () {
      final decodedMap = _decodeJsonObject(codec.encode(puzzle));
      decodedMap['unexpectedTopLevel'] = 'ignored';
      decodedMap['borderObjects'] = [
        {
          'orientation': 'horizontal',
          'columnIndex': 0,
          'nextRowIndex': 0,
          'objectType': 'window',
          'futureFlag': true,
        },
      ];

      final decoded = codec.decode(jsonEncode(decodedMap));

      expect(decoded.borderObjects, {
        const BorderEdge.horizontal(columnIndex: 0, nextRowIndex: 0):
            ObjectType.window,
      });
    });

    test(
      'given invalid borderObjects entries, when decoded, then it fails',
      () {
        String withBorderObjects(Object? value) {
          final map = _decodeJsonObject(codec.encode(puzzle));
          map['borderObjects'] = value;
          return jsonEncode(map);
        }

        expect(
          () => codec.decode(withBorderObjects('bad')),
          throwsFormatException,
        );
        expect(
          () => codec.decode(
            withBorderObjects([
              {
                'orientation': 'diagonal',
                'columnIndex': 0,
                'nextRowIndex': 0,
                'objectType': 'window',
              },
            ]),
          ),
          throwsFormatException,
        );
        expect(
          () => codec.decode(
            withBorderObjects([
              {
                'orientation': 'horizontal',
                'columnIndex': 2,
                'nextRowIndex': 0,
                'objectType': 'window',
              },
            ]),
          ),
          throwsFormatException,
        );
        expect(
          () => codec.decode(
            withBorderObjects([
              {
                'orientation': 'vertical',
                'nextColumnIndex': 0,
                'rowIndex': 2,
                'objectType': 'window',
              },
            ]),
          ),
          throwsFormatException,
        );
        expect(
          () => codec.decode(
            withBorderObjects([
              {
                'orientation': 'horizontal',
                'columnIndex': 0,
                'nextRowIndex': 0,
                'objectType': 'flower',
              },
            ]),
          ),
          throwsFormatException,
        );
        expect(
          () => codec.decode(
            withBorderObjects([
              {
                'orientation': 'horizontal',
                'columnIndex': 0,
                'nextRowIndex': 0,
                'objectType': 'window',
              },
              {
                'orientation': 'horizontal',
                'columnIndex': 0,
                'nextRowIndex': 0,
                'objectType': 'window',
              },
            ]),
          ),
          throwsFormatException,
        );
        expect(
          () => codec.decode(
            withBorderObjects([
              {
                'orientation': 'horizontal',
                'columnIndex': 1,
                'nextRowIndex': 1,
                'objectType': 'window',
              },
            ]),
          ),
          throwsFormatException,
        );
        expect(
          () => codec.decode(
            withBorderObjects([
              {
                'orientation': 'horizontal',
                'columnIndex': 0,
                'nextRowIndex': 2,
                'objectType': 'window',
              },
            ]),
          ),
          throwsFormatException,
        );
      },
    );

    test('given a cell holding a border object type, when decoded, then it '
        'fails', () {
      final json = codec
          .encode(puzzle)
          .replaceFirst(
            '"objectType":"craftingTable"',
            '"objectType":"window"',
          );

      expect(() => codec.decode(json), throwsFormatException);
    });

    test('given a cell with a room definition but no room, when decoded, then '
        'it fails', () {
      final json = codec
          .encode(puzzle)
          .replaceFirst('"roomId":0,', '"roomId":null,');

      expect(() => codec.decode(json), throwsFormatException);
    });

    test(
      'given a version 4 puzzle, then the default migrations upgrade it',
      () {
        final json = codec
            .encode(puzzle)
            .replaceFirst('"schemaVersion":5', '"schemaVersion":4');

        final result = codec.decodeEntry(id: 'storage-1', rawJson: json);

        expect(
          result,
          DecodedUnreadablePuzzle(
            UpgradeablePuzzle(
              id: 'storage-1',
              name: 'Villa',
              schemaVersion: 4,
              rawJson: json,
            ),
          ),
        );
      },
    );

    group('given an older schema version', () {
      const migratingCodec = PuzzleJsonCodec(
        migrations: SchemaMigrationRegistry(
          latestVersion: PuzzleJsonCodec.schemaVersion,
          steps: {PuzzleJsonCodec.schemaVersion - 1: _keepJson},
        ),
      );

      String encodeAtVersion(int version) => jsonEncode({
        ..._decodeJsonObject(codec.encode(puzzle)),
        'schemaVersion': version,
      });

      test('when decoded as an entry, then it is upgradeable', () {
        final json = encodeAtVersion(PuzzleJsonCodec.schemaVersion - 1);

        final result = migratingCodec.decodeEntry(
          id: 'storage-id',
          rawJson: json,
        );

        expect(
          result,
          DecodedUnreadablePuzzle(
            UpgradeablePuzzle(
              id: 'storage-id',
              name: 'Villa',
              schemaVersion: PuzzleJsonCodec.schemaVersion - 1,
              rawJson: json,
            ),
          ),
        );
      });

      test('without a migration path, then it is unsupported', () {
        final json = encodeAtVersion(1);

        final result = codec.decodeEntry(id: 'storage-id', rawJson: json);

        expect(
          result,
          DecodedUnreadablePuzzle(
            UnsupportedVersionPuzzle(
              id: 'storage-id',
              name: 'Villa',
              schemaVersion: 1,
              rawJson: json,
            ),
          ),
        );
      });

      test('when a future version is decoded, then it is unsupported', () {
        final json = encodeAtVersion(PuzzleJsonCodec.schemaVersion + 1);

        final result = codec.decodeEntry(id: 'storage-id', rawJson: json);

        expect(
          result,
          DecodedUnreadablePuzzle(
            UnsupportedVersionPuzzle(
              id: 'storage-id',
              name: 'Villa',
              schemaVersion: PuzzleJsonCodec.schemaVersion + 1,
              rawJson: json,
            ),
          ),
        );
      });

      test('without a name, then it falls back to the storage key', () {
        const json = '{"schemaVersion":1,"id":"inner"}';

        final result = codec.decodeEntry(id: 'storage-key', rawJson: json);

        expect(
          result,
          const DecodedUnreadablePuzzle(
            UnsupportedVersionPuzzle(
              id: 'storage-key',
              name: 'storage-key',
              schemaVersion: 1,
              rawJson: json,
            ),
          ),
        );
      });

      test('when it is upgraded, then the latest puzzle is decoded', () {
        final entry = migratingCodec.decodeEntry(
          id: 'puzzle-1',
          rawJson: encodeAtVersion(PuzzleJsonCodec.schemaVersion - 1),
        );
        final upgradeable = switch (entry) {
          DecodedUnreadablePuzzle(
            puzzle: final UpgradeablePuzzle upgradeable,
          ) =>
            upgradeable,
          _ => fail('Expected UpgradeablePuzzle, got $entry'),
        };

        expect(migratingCodec.upgrade(upgradeable), puzzle);
      });

      test('when its ID is replaced, then the stored JSON follows', () {
        final entry = migratingCodec.decodeEntry(
          id: 'puzzle-1',
          rawJson: encodeAtVersion(PuzzleJsonCodec.schemaVersion - 1),
        );
        final upgradeable = switch (entry) {
          DecodedUnreadablePuzzle(
            puzzle: final UpgradeablePuzzle upgradeable,
          ) =>
            upgradeable,
          _ => fail('Expected UpgradeablePuzzle, got $entry'),
        };

        final replaced = upgradeable.copyWith(id: 'other');

        expect(replaced.id, 'other');
        expect(jsonDecode(replaced.rawJson), containsPair('id', 'other'));
        expect(
          jsonDecode(replaced.rawJson),
          containsPair('schemaVersion', PuzzleJsonCodec.schemaVersion - 1),
        );
      });
    });

    test('given the latest schema version, then decodeEntry returns it', () {
      final result = codec.decodeEntry(
        id: 'puzzle-1',
        rawJson: codec.encode(puzzle),
      );

      expect(result, DecodedPuzzle(puzzle));
    });

    test('exposes the latest schema version from migrations', () {
      const customCodec = PuzzleJsonCodec(
        migrations: SchemaMigrationRegistry(latestVersion: 9),
      );

      expect(codec.latestSchemaVersion, PuzzleJsonCodec.schemaVersion);
      expect(customCodec.latestSchemaVersion, 9);
    });

    group('given broken stored entries', () {
      test('with malformed JSON, then name falls back to storage key', () {
        const rawJson = '{not json';

        final result = codec.decodeEntry(id: 'broken-1', rawJson: rawJson);

        final broken = switch (result) {
          DecodedUnreadablePuzzle(puzzle: final BrokenPuzzle broken) => broken,
          _ => fail('Expected BrokenPuzzle, got $result'),
        };
        expect(broken.id, 'broken-1');
        expect(broken.name, 'broken-1');
        expect(broken.rawJson, rawJson);
        expect(broken.errorMessage, isNotEmpty);
      });

      test('with current schema and readable name, then name is kept', () {
        const rawJson = '{"schemaVersion":5,"name":"Kaputte Villa"}';

        final result = codec.decodeEntry(id: 'broken-2', rawJson: rawJson);

        expect(
          result,
          const DecodedUnreadablePuzzle(
            BrokenPuzzle(
              id: 'broken-2',
              name: 'Kaputte Villa',
              rawJson: rawJson,
              errorMessage: 'Not a puzzle',
            ),
          ),
        );
      });

      test('without schema version and without name, then it is broken', () {
        const rawJson = '{"foo":1}';

        final result = codec.decodeEntry(id: 'broken-3', rawJson: rawJson);

        expect(
          result,
          const DecodedUnreadablePuzzle(
            BrokenPuzzle(
              id: 'broken-3',
              name: 'broken-3',
              rawJson: rawJson,
              errorMessage: 'Not a puzzle',
            ),
          ),
        );
      });
    });
  });
}

Map<String, Object?> _decodeJsonObject(String json) =>
    switch (jsonDecode(json)) {
      final Map<String, Object?> object => object,
      final other => fail('Expected JSON object, got $other'),
    };

List<Object?> _jsonList(Object? value) => switch (value) {
  final List<Object?> list => list,
  final other => fail('Expected JSON list, got $other'),
};

Map<String, Object?> _keepJson(Map<String, Object?> json) => json;
