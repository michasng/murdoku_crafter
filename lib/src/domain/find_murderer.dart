import 'package:collection/collection.dart';

import 'compute_areas.dart';
import 'person.dart';
import 'puzzle.dart';
import 'solution.dart';

Person? findMurderer(Puzzle puzzle, Solution solution) {
  final victim = puzzle.persons.firstWhereOrNull((person) => person.isVictim);
  final victimPosition = solution.positionsByPersonId[victim?.id];
  if (victimPosition == null) return null;
  final victimArea = computeAreas(puzzle)
      .firstWhereOrNull((area) => area.cells.contains(victimPosition));
  if (victimArea == null) return null;
  final suspectsInArea = puzzle.persons.where(
    (person) =>
        !person.isVictim &&
        victimArea.cells.contains(solution.positionsByPersonId[person.id]),
  );
  return suspectsInArea.singleOrNull;
}
