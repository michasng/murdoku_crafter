import 'package:collection/collection.dart';

import 'character.dart';
import 'compute_areas.dart';
import 'puzzle.dart';
import 'solution.dart';

/// The only suspect in the victim's area in [solution] of [puzzle], or
/// `null` if there is no such single suspect.
Character? findMurderer(Puzzle puzzle, Solution solution) {
  final victim = puzzle.characters.firstWhereOrNull(
    (character) => character.isVictim,
  );
  final victimPosition = solution.positionsByCharacterId[victim?.id];
  if (victimPosition == null) return null;
  final victimArea = computeAreas(puzzle)
      .firstWhereOrNull((area) => area.cells.contains(victimPosition));
  if (victimArea == null) return null;
  final suspectsInArea = puzzle.characters.where(
    (character) =>
        !character.isVictim &&
        victimArea.cells.contains(
          solution.positionsByCharacterId[character.id],
        ),
  );
  return suspectsInArea.singleOrNull;
}
