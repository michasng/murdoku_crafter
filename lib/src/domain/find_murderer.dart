import 'package:collection/collection.dart';

import 'compute_rooms.dart';
import 'person.dart';
import 'puzzle.dart';
import 'solution.dart';

Person? findMurderer(Puzzle puzzle, Solution solution) {
  final victim = puzzle.persons.firstWhereOrNull((person) => person.isVictim);
  final victimPosition = solution.positionsByPersonId[victim?.id];
  if (victimPosition == null) return null;
  final victimRoom = computeRooms(puzzle)
      .firstWhereOrNull((room) => room.cells.contains(victimPosition));
  if (victimRoom == null) return null;
  final suspectsInRoom = puzzle.persons.where(
    (person) =>
        !person.isVictim &&
        victimRoom.cells.contains(solution.positionsByPersonId[person.id]),
  );
  return suspectsInRoom.singleOrNull;
}
