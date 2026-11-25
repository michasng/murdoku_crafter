import '../../domain/index.dart';
import 'solver_context.dart';

const _victimAreaCharacterCount = 2;

/// Whether [placements] of some or all characters, keyed by character ID,
/// break no rule or clue; placing further characters never repairs a
/// broken one, and rules about every character only apply once all are
/// placed.
bool isPlacementConsistent(
  SolverContext context,
  Map<int, CellPosition> placements,
) {
  final positions = placements.values.toList();
  if (!_haveDistinctLines(positions)) return false;
  final isComplete = context.characters.every(
    (character) => placements.containsKey(character.id),
  );
  final victim = context.victim;
  if (victim != null &&
      !_holdsVictimRule(context, placements, victim.id, isComplete)) {
    return false;
  }
  return context.characters.every((character) {
    final clue = character.clue;
    final position = placements[character.id];
    if (clue == null || position == null) return true;
    return _holdsClue(context, placements, character.id, position, clue);
  });
}

bool _haveDistinctLines(List<CellPosition> positions) =>
    positions.map((position) => position.row).toSet().length ==
        positions.length &&
    positions.map((position) => position.column).toSet().length ==
        positions.length;

bool _holdsVictimRule(
  SolverContext context,
  Map<int, CellPosition> placements,
  int victimId,
  bool isComplete,
) {
  final victimPosition = placements[victimId];
  if (victimPosition == null) return true;
  final victimAreaCharacterCount = placements.values
      .where(
        (position) => context.mapFacts.areInSameArea(position, victimPosition),
      )
      .length;
  if (isComplete) {
    return victimAreaCharacterCount == _victimAreaCharacterCount;
  }
  return victimAreaCharacterCount <= _victimAreaCharacterCount;
}

bool _holdsClue(
  SolverContext context,
  Map<int, CellPosition> placements,
  int characterId,
  CellPosition position,
  Clue clue,
) {
  final others = {
    for (final MapEntry(key: otherId, value: otherPosition)
        in placements.entries)
      if (otherId != characterId) otherId: otherPosition,
  };
  return switch (clue) {
    BesideClue(:final objectType, :final isOnlyPerson) => _holdsCondition(
      (position) => context.mapFacts.isBesideObject(position, objectType),
      position,
      others.values,
      isOnlyPerson: isOnlyPerson,
    ),
    OnClue(:final objectType, :final isOnlyPerson) => _holdsCondition(
      (position) => context.puzzle.cellAt(position).objectType == objectType,
      position,
      others.values,
      isOnlyPerson: isOnlyPerson,
    ),
    DirectionClue(:final direction, :final characterId, :final isOnlyPerson) =>
      _holdsDirection(
        direction,
        others,
        position,
        referencedCharacterId: characterId,
        isOnlyPerson: isOnlyPerson,
      ),
    InRowClue(:final row) => position.row == row,
    InColumnClue(:final column) => position.column == column,
    AloneClue() => others.values.every(
      (other) => !context.mapFacts.areInSameArea(position, other),
    ),
    AloneWithClue(:final characterId) => others.entries.every(
      (other) =>
          context.mapFacts.areInSameArea(position, other.value) ==
          (other.key == characterId),
    ),
  };
}

bool _holdsCondition(
  bool Function(CellPosition position) condition,
  CellPosition position,
  Iterable<CellPosition> otherPositions, {
  required bool isOnlyPerson,
}) => condition(position) && (!isOnlyPerson || !otherPositions.any(condition));

bool _holdsDirection(
  CardinalDirection direction,
  Map<int, CellPosition> others,
  CellPosition position, {
  required int referencedCharacterId,
  required bool isOnlyPerson,
}) {
  final referencedPosition = others[referencedCharacterId];
  if (referencedPosition == null) return true;
  bool isInDirection(CellPosition candidate) => switch (direction) {
    CardinalDirection.north => candidate.row < referencedPosition.row,
    CardinalDirection.south => candidate.row > referencedPosition.row,
    CardinalDirection.west => candidate.column < referencedPosition.column,
    CardinalDirection.east => candidate.column > referencedPosition.column,
  };
  return _holdsCondition(
    isInDirection,
    position,
    others.values,
    isOnlyPerson: isOnlyPerson,
  );
}
