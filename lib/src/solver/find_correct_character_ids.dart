import '../domain/index.dart';

/// The IDs of the characters in [puzzle] whose cell in [positionsByCharacterId]
/// breaks none of the solver's conditions: their own clue holds, no unique
/// condition of another person also holds for them, and nobody else shares
/// their row or column. Characters without a cell are never correct.
Set<int> findCorrectCharacterIds(
  Puzzle puzzle,
  Map<int, CellPosition> positionsByCharacterId,
) {
  final mapFacts = MapFacts(puzzle);
  final options = <int, Set<CellPosition>>{
    for (final MapEntry(:key, :value) in positionsByCharacterId.entries)
      key: {value},
  };
  bool holds(Condition condition, Character character, CellPosition cell) =>
      condition.evaluate(
        owner: character,
        cell: cell,
        mapFacts: mapFacts,
        options: options,
      ) ==
      Truth.yes;

  final placedCharacters = [
    for (final character in puzzle.characters)
      if (positionsByCharacterId.containsKey(character.id)) character,
  ];
  final incorrectIds = {for (final character in puzzle.characters) character.id}
    ..removeAll(placedCharacters.map((character) => character.id));
  for (final character in placedCharacters) {
    final cell = positionsByCharacterId[character.id];
    if (cell == null) continue;
    if (!character.clue.conditions.every(
      (condition) => holds(condition, character, cell),
    )) {
      incorrectIds.add(character.id);
    }
    for (final other in placedCharacters) {
      final otherCell = positionsByCharacterId[other.id];
      if (other.id == character.id || otherCell == null) continue;
      final sharesLine =
          otherCell.row == cell.row || otherCell.column == cell.column;
      final breaksUniqueness = character.clue.conditions.any(
        (condition) => condition.isUnique && holds(condition, other, otherCell),
      );
      if (sharesLine || breaksUniqueness) {
        incorrectIds
          ..add(character.id)
          ..add(other.id);
      }
    }
  }
  return {
    for (final character in puzzle.characters)
      if (!incorrectIds.contains(character.id)) character.id,
  };
}
