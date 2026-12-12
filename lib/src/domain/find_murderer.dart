import 'package:collection/collection.dart';

import 'character.dart';
import 'compute_rooms.dart';
import 'puzzle.dart';
import 'solution.dart';

/// The only suspect in the victim's room in [solution] of [puzzle], or
/// `null` if there is no such single suspect.
Character? findMurderer(Puzzle puzzle, Solution solution) {
  final victim = puzzle.characters.firstWhereOrNull(
    (character) => character.isVictim,
  );
  final victimPosition = solution.positionsByCharacterId[victim?.id];
  if (victimPosition == null) return null;
  final victimRoom = computeRooms(puzzle)
      .firstWhereOrNull((room) => room.cells.contains(victimPosition));
  if (victimRoom == null) return null;
  final suspectsInRoom = puzzle.characters.where(
    (character) =>
        !character.isVictim &&
        victimRoom.cells.contains(
          solution.positionsByCharacterId[character.id],
        ),
  );
  return suspectsInRoom.singleOrNull;
}
