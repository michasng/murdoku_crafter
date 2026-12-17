import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/normalize_room_ids.dart';

const _emptyCellSymbol = '.';
const _firstRoomSymbol = 'a';

const antonId = 0;

const biankaId = 1;

const ottoId = 2;

const carlaId = 3;

const doraId = 4;

Character anton([Clue clue = Clue.none]) => Character(
  id: antonId,
  name: 'Anton',
  gender: Gender.man,
  skin: Skin.defaultSkin,
  isVictim: false,
  clue: clue,
);

Character bianka([Clue clue = Clue.none]) => Character(
  id: biankaId,
  name: 'Bianka',
  gender: Gender.woman,
  skin: Skin.defaultSkin,
  isVictim: false,
  clue: clue,
);

Character carla([Clue clue = Clue.none]) => Character(
  id: carlaId,
  name: 'Carla',
  gender: Gender.woman,
  skin: Skin.defaultSkin,
  isVictim: false,
  clue: clue,
);

Character dora([Clue clue = Clue.none]) => Character(
  id: doraId,
  name: 'Dora',
  gender: Gender.woman,
  skin: Skin.defaultSkin,
  isVictim: false,
  clue: clue,
);

const otto = Character(
  id: ottoId,
  name: 'Otto',
  gender: Gender.man,
  skin: Skin.defaultSkin,
  isVictim: true,
);

Clue onObjectClue(ObjectType objectType, {bool isUnique = false}) => Clue([
  OnCondition(objectTypes: {objectType}, isUnique: isUnique, isNegated: false),
]);

Clue besideObjectClue(ObjectType objectType, {bool isUnique = false}) => Clue([
  BesideCondition(
    objectTypes: {objectType},
    isUnique: isUnique,
    isNegated: false,
  ),
]);

Clue inRowClue(int row) => Clue([InRowCondition(row: row, isNegated: false)]);

Clue rowColumnClue(int row, int column) => Clue([
  InRowCondition(row: row, isNegated: false),
  InColumnCondition(column: column, isNegated: false),
]);

Clue inColumnClue(int column) =>
    Clue([InColumnCondition(column: column, isNegated: false)]);

Clue directionClue(
  CardinalDirection direction,
  int characterId, {
  bool isUnique = false,
}) => Clue([
  DirectionCondition(
    directions: {direction},
    person: NamedPerson(characterId),
    isUnique: isUnique,
  ),
]);

Clue directionToSuspectClue(CardinalDirection direction) => Clue([
  DirectionCondition(
    directions: {direction},
    person: const AnySuspect(),
    isUnique: false,
  ),
]);

Clue directionToGenderClue(CardinalDirection direction, Gender gender) => Clue([
  DirectionCondition(
    directions: {direction},
    person: AnyPersonOfGender(gender),
    isUnique: false,
  ),
]);

Clue objectDirectionClue(
  Set<CardinalDirection> directions,
  ObjectType objectType, {
  bool isUnique = false,
}) => Clue([
  DirectionCondition(
    directions: directions,
    objectType: objectType,
    isUnique: isUnique,
  ),
]);

Clue aloneClue() => Clue([
  AloneWithCountCondition(count: 0, isUnique: false, isNegated: false),
]);

Clue aloneWithClue(int characterId) => Clue([
  AloneWithCondition(persons: [NamedPerson(characterId)], isNegated: false),
]);

Clue aloneWithGenderClue(Gender gender, {bool isNegated = false}) => Clue([
  AloneWithCondition(
    persons: [AnyPersonOfGender(gender)],
    isNegated: isNegated,
  ),
]);

Puzzle buildTestPuzzle({
  required List<String> roomRows,
  Map<CellPosition, ObjectType> objects = const {},
  required List<Character> characters,
}) {
  final symbols = roomRows.join().split('').toSet()..remove(_emptyCellSymbol);
  return normalizeRoomIds(
    Puzzle(
      id: 'test',
      name: 'Test',
      columnCount: roomRows.first.length,
      rowCount: roomRows.length,
      cells: [
        for (final (row, roomRow) in roomRows.indexed)
          for (final (column, symbol) in roomRow.split('').indexed)
            Cell(
              roomDefinitionId: symbol == _emptyCellSymbol
                  ? null
                  : _roomDefinitionIdOf(symbol),
              roomId: symbol == _emptyCellSymbol
                  ? null
                  : _roomDefinitionIdOf(symbol),
              objectType: objects[CellPosition(column: column, row: row)],
            ),
      ],
      roomDefinitions: [
        for (final symbol in symbols)
          RoomDefinition(
            id: _roomDefinitionIdOf(symbol),
            name: symbol,
            texture: RoomTexture.defaultTexture,
          ),
      ],
      characters: characters,
      status: PuzzleStatus.unchecked,
    ),
  );
}

int _roomDefinitionIdOf(String symbol) =>
    symbol.codeUnitAt(0) - _firstRoomSymbol.codeUnitAt(0);
