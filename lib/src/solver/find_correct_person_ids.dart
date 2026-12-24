import '../domain/index.dart';

Set<int> findCorrectPersonIds(
  Puzzle puzzle,
  Map<int, CellPosition> positionsByPersonId,
) {
  final uniqueSolution = puzzle.solution;
  if (uniqueSolution != null) {
    return {
      for (final person in puzzle.persons)
        if (positionsByPersonId[person.id] != null &&
            positionsByPersonId[person.id] ==
                uniqueSolution.positionsByPersonId[person.id])
          person.id,
    };
  }
  final gridFacts = GridFacts(puzzle);
  final options = <int, Set<CellPosition>>{
    for (final MapEntry(:key, :value) in positionsByPersonId.entries)
      key: {value},
  };
  bool holds(Condition condition, Person person, CellPosition cell) =>
      condition.evaluate(
        owner: person,
        cell: cell,
        gridFacts: gridFacts,
        options: options,
      ) ==
      Truth.yes;

  final placedPersons = [
    for (final person in puzzle.persons)
      if (positionsByPersonId.containsKey(person.id)) person,
  ];
  final incorrectIds = {for (final person in puzzle.persons) person.id}
    ..removeAll(placedPersons.map((person) => person.id));
  for (final person in placedPersons) {
    final cell = positionsByPersonId[person.id];
    if (cell == null) continue;
    if (!person.clue.conditions.every(
      (condition) => holds(condition, person, cell),
    )) {
      incorrectIds.add(person.id);
    }
    for (final other in placedPersons) {
      final otherCell = positionsByPersonId[other.id];
      if (other.id == person.id || otherCell == null) continue;
      final sharesLine =
          otherCell.row == cell.row || otherCell.column == cell.column;
      final breaksUniqueness = person.clue.conditions.any(
        (condition) => condition.isUnique && holds(condition, other, otherCell),
      );
      if (sharesLine || breaksUniqueness) {
        incorrectIds
          ..add(person.id)
          ..add(other.id);
      }
    }
  }
  return {
    for (final person in puzzle.persons)
      if (!incorrectIds.contains(person.id)) person.id,
  };
}
