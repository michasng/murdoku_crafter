import 'package:murdoku_maker/src/domain/index.dart';

const _emptyCellSymbol = '.';
const _firstAreaSymbol = 'a';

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

/// A clue that the character is alone in their area.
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

/// A puzzle whose map is drawn by [areaRows], one string per row: each
/// letter is an area definition ("a", "b", …), "." an empty cell.
Puzzle buildTestPuzzle({
  required List<String> areaRows,
  Map<CellPosition, ObjectType> objects = const {},
  required List<Character> characters,
}) {
  final symbols = areaRows.join().split('').toSet()..remove(_emptyCellSymbol);
  return Puzzle(
    id: 'test',
    name: 'Test',
    columnCount: areaRows.first.length,
    rowCount: areaRows.length,
    cells: [
      for (final (row, areaRow) in areaRows.indexed)
        for (final (column, symbol) in areaRow.split('').indexed)
          Cell(
            areaDefinitionId: symbol == _emptyCellSymbol
                ? null
                : _areaDefinitionIdOf(symbol),
            objectType: objects[CellPosition(column: column, row: row)],
          ),
    ],
    areaDefinitions: [
      for (final symbol in symbols)
        AreaDefinition(
          id: _areaDefinitionIdOf(symbol),
          name: symbol,
          texture: AreaTexture.values.first,
        ),
    ],
    characters: characters,
    status: PuzzleStatus.unchecked,
  );
}

int _areaDefinitionIdOf(String symbol) =>
    symbol.codeUnitAt(0) - _firstAreaSymbol.codeUnitAt(0);
