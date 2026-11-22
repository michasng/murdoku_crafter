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

/// Anton with [clue].
Character anton([Clue? clue]) => Character(
  id: antonId,
  name: 'Anton',
  avatar: Avatar.standard,
  isVictim: false,
  clue: clue,
);

/// Bianka with [clue].
Character bianka([Clue? clue]) => Character(
  id: biankaId,
  name: 'Bianka',
  avatar: Avatar.standard,
  isVictim: false,
  clue: clue,
);

/// Carla with [clue].
Character carla([Clue? clue]) => Character(
  id: carlaId,
  name: 'Carla',
  avatar: Avatar.standard,
  isVictim: false,
  clue: clue,
);

/// Otto, the victim.
const otto = Character(
  id: ottoId,
  name: 'Otto',
  avatar: Avatar.standard,
  isVictim: true,
);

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
