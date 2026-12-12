import 'package:murdoku_maker/src/domain/index.dart';

const _emptyCellSymbol = '.';
const _firstRoomSymbol = 'a';

/// Anton, a suspect.
const antonId = 0;

/// Bianka, a suspect.
const biankaId = 1;

/// Otto, the victim.
const ottoId = 2;

/// Carla, a suspect.
const carlaId = 3;

/// Dora, a suspect.
const doraId = 4;

/// Anton with [clue].
Character anton([Clue clue = Clue.none]) => Character(
  id: antonId,
  name: 'Anton',
  gender: Gender.man,
  avatar: Avatar.standard,
  isVictim: false,
  clue: clue,
);

/// Bianka with [clue].
Character bianka([Clue clue = Clue.none]) => Character(
  id: biankaId,
  name: 'Bianka',
  gender: Gender.woman,
  avatar: Avatar.standard,
  isVictim: false,
  clue: clue,
);

/// Carla with [clue].
Character carla([Clue clue = Clue.none]) => Character(
  id: carlaId,
  name: 'Carla',
  gender: Gender.woman,
  avatar: Avatar.standard,
  isVictim: false,
  clue: clue,
);

/// Dora with [clue].
Character dora([Clue clue = Clue.none]) => Character(
  id: doraId,
  name: 'Dora',
  gender: Gender.woman,
  avatar: Avatar.standard,
  isVictim: false,
  clue: clue,
);

/// Otto, the victim.
const otto = Character(
  id: ottoId,
  name: 'Otto',
  gender: Gender.man,
  avatar: Avatar.standard,
  isVictim: true,
);

/// A clue that the character is on [objectType].
Clue onObjectClue(ObjectType objectType, {bool isUnique = false}) => Clue([
  OnCondition(objectTypes: {objectType}, isUnique: isUnique, isNegated: false),
]);

/// A clue that the character is beside [objectType].
Clue besideObjectClue(ObjectType objectType, {bool isUnique = false}) => Clue([
  BesideCondition(
    objectTypes: {objectType},
    isUnique: isUnique,
    isNegated: false,
  ),
]);

/// A clue that the character is in the zero-based [row].
Clue inRowClue(int row) => Clue([InRowCondition(row: row, isNegated: false)]);

/// A clue that the character is in the zero-based [row] and [column].
Clue rowColumnClue(int row, int column) => Clue([
  InRowCondition(row: row, isNegated: false),
  InColumnCondition(column: column, isNegated: false),
]);

/// A clue that the character is in the zero-based [column].
Clue inColumnClue(int column) =>
    Clue([InColumnCondition(column: column, isNegated: false)]);

/// A clue that the character is in [direction] of [characterId].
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

/// A clue that the character is in [direction] of a suspect.
Clue directionToSuspectClue(CardinalDirection direction) => Clue([
  DirectionCondition(
    directions: {direction},
    person: const AnySuspect(),
    isUnique: false,
  ),
]);

/// A clue that the character is in [direction] of a person of [gender].
Clue directionToGenderClue(CardinalDirection direction, Gender gender) => Clue([
  DirectionCondition(
    directions: {direction},
    person: AnyPersonOfGender(gender),
    isUnique: false,
  ),
]);

/// A clue that the character is in all of [directions] of an [objectType].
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

/// A clue that the character is alone in their room.
Clue aloneClue() => Clue([
  AloneWithCountCondition(count: 0, isUnique: false, isNegated: false),
]);

/// A clue that the character is alone with [characterId].
Clue aloneWithClue(int characterId) => Clue([
  AloneWithCondition(persons: [NamedPerson(characterId)], isNegated: false),
]);

/// A clue that the character is alone with a person of [gender], or not
/// when [isNegated].
Clue aloneWithGenderClue(Gender gender, {bool isNegated = false}) => Clue([
  AloneWithCondition(
    persons: [AnyPersonOfGender(gender)],
    isNegated: isNegated,
  ),
]);

/// A puzzle whose map is drawn by [roomRows], one string per row: each
/// letter is a room definition ("a", "b", …), "." an empty cell.
Puzzle buildTestPuzzle({
  required List<String> roomRows,
  Map<CellPosition, ObjectType> objects = const {},
  required List<Character> characters,
}) {
  final symbols = roomRows.join().split('').toSet()..remove(_emptyCellSymbol);
  return Puzzle(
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
  );
}

int _roomDefinitionIdOf(String symbol) =>
    symbol.codeUnitAt(0) - _firstRoomSymbol.codeUnitAt(0);
