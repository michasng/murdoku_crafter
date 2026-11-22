import 'package:collection/collection.dart';

import '../../domain/index.dart';

/// The facts about a puzzle that solver rules look up repeatedly.
final class SolverContext {
  /// Collects the facts about [puzzle].
  SolverContext(this.puzzle)
    : areaCells = [for (final area in computeAreas(puzzle)) area.cells] {
    _areaIndexByCell = {
      for (final (index, cells) in areaCells.indexed)
        for (final cell in cells) cell: index,
    };
  }

  /// The puzzle being solved.
  final Puzzle puzzle;

  /// The cells of each area of the map.
  final List<Set<CellPosition>> areaCells;

  late final Map<CellPosition, int> _areaIndexByCell;

  /// The characters to place.
  List<Character> get characters => puzzle.characters;

  /// The victim, if the puzzle has one.
  Character? get victim =>
      characters.firstWhereOrNull((character) => character.isVictim);

  /// The name of the character with [characterId].
  String nameOf(int characterId) =>
      characters.firstWhere((character) => character.id == characterId).name;

  /// The cells of the map a character can stand on, in reading order.
  List<CellPosition> get occupiableCells => [
    for (var row = 0; row < puzzle.rowCount; row++)
      for (var column = 0; column < puzzle.columnCount; column++)
        if (CellPosition(column: column, row: row) case final position
            when _isOccupiable(puzzle.cellAt(position)))
          position,
  ];

  /// Whether [first] and [second] belong to the same area.
  bool areInSameArea(CellPosition first, CellPosition second) =>
      _areaIndexByCell[first] == _areaIndexByCell[second];

  /// Whether [position] is directly beside an object of [objectType] in the
  /// same area.
  bool isBesideObject(CellPosition position, ObjectType objectType) =>
      [
        CellPosition(column: position.column - 1, row: position.row),
        CellPosition(column: position.column + 1, row: position.row),
        CellPosition(column: position.column, row: position.row - 1),
        CellPosition(column: position.column, row: position.row + 1),
      ].any(
        (neighbor) =>
            _areaIndexByCell.containsKey(neighbor) &&
            areInSameArea(position, neighbor) &&
            puzzle.cellAt(neighbor).objectType == objectType,
      );

  bool _isOccupiable(Cell cell) =>
      !cell.isEmpty && cell.objectType?.isOccupiable != false;
}
