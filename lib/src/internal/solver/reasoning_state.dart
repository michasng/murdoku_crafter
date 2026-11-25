import '../../domain/index.dart';
import '../../solver/solver_step.dart';
import 'find_cells_blocked_by_every_option.dart';

/// A character that became placed through another one's placement.
typedef ImpliedNarrowing = ({int narrowedCharacterId, int placedCharacterId});

/// The cells each character can still be on while reasoning, and the logged
/// steps those options rely on.
final class ReasoningState {
  /// Creates a state with [options] relying on [originsByCharacterId].
  ReasoningState({
    required this.options,
    required this.occupiableCells,
    Map<int, Set<SolverStep>>? originsByCharacterId,
    Set<int>? placedCharacterIds,
  }) : originsByCharacterId = originsByCharacterId ?? {},
       _placedCharacterIds = placedCharacterIds ?? {};

  /// The cells each character can still be on.
  final CharacterOptions options;

  /// The cells a character can be on at all.
  final List<CellPosition> occupiableCells;

  /// The logged steps each character's options rely on.
  final Map<int, Set<SolverStep>> originsByCharacterId;

  final Set<int> _placedCharacterIds;

  /// An independent copy to try assumptions on.
  ReasoningState copy() => ReasoningState(
    options: {
      for (final MapEntry(:key, :value) in options.entries) key: {...value},
    },
    occupiableCells: occupiableCells,
    originsByCharacterId: {
      for (final MapEntry(:key, :value) in originsByCharacterId.entries)
        key: {...value},
    },
    placedCharacterIds: {..._placedCharacterIds},
  );

  /// The ID of a character without any cell left, if there is one.
  int? get stuckCharacterId {
    for (final MapEntry(:key, :value) in options.entries) {
      if (value.isEmpty) return key;
    }
    return null;
  }

  /// The IDs of the characters with more than one cell left.
  List<int> get undecidedCharacterIds => [
    for (final MapEntry(:key, :value) in options.entries)
      if (value.length > 1) key,
  ];

  /// The logged steps the options of [characterIds] rely on.
  Set<SolverStep> originsOf(Iterable<int> characterIds) => {
    for (final characterId in characterIds)
      ...?originsByCharacterId[characterId],
  };

  /// Rules out the cells that newly placed characters block for everyone
  /// else, returning who was narrowed because of whom.
  List<ImpliedNarrowing> propagatePlacements() {
    final narrowings = <ImpliedNarrowing>[];
    var hasChanged = true;
    while (hasChanged) {
      hasChanged = false;
      for (final MapEntry(key: placedId, value: cells) in options.entries) {
        if (cells.length != 1 || !_placedCharacterIds.add(placedId)) continue;
        hasChanged = true;
        final blockedCells = findCellsBlockedByEveryOption(
          occupiableCells,
          cells,
        );
        for (final MapEntry(key: otherId, value: otherCells)
            in options.entries) {
          if (otherId == placedId) continue;
          final cellCount = otherCells.length;
          otherCells.removeAll(blockedCells);
          if (otherCells.length == cellCount) continue;
          narrowings.add((
            narrowedCharacterId: otherId,
            placedCharacterId: placedId,
          ));
        }
      }
    }
    return narrowings;
  }

  /// Makes narrowed characters rely on the steps behind the placements that
  /// narrowed them.
  void inheritOrigins(List<ImpliedNarrowing> narrowings) {
    for (final narrowing in narrowings) {
      originsByCharacterId[narrowing.narrowedCharacterId] = {
        ...?originsByCharacterId[narrowing.narrowedCharacterId],
        ...?originsByCharacterId[narrowing.placedCharacterId],
      };
    }
  }

  /// Assumes [characterId] is on [cell] and applies what that places.
  void assume(int characterId, CellPosition cell) {
    options[characterId] = {cell};
    inheritOrigins(propagatePlacements());
  }
}
