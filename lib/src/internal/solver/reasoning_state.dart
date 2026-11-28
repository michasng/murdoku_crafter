import '../../domain/index.dart';
import '../../solver/solver_step.dart';
import 'find_cells_blocked_by_every_option.dart';

/// The cells each character can still be on while reasoning, and the logged
/// steps that excluded each other cell.
final class ReasoningState {
  /// Creates a state with [options] and per-cell
  /// [exclusionOriginsByCharacterId].
  ReasoningState({
    required this.options,
    required this.occupiableCells,
    Map<int, Map<CellPosition, Set<SolverStep>>>? exclusionOriginsByCharacterId,
    Set<int>? placedCharacterIds,
  }) : _exclusionOriginsByCharacterId = exclusionOriginsByCharacterId ?? {},
       _placedCharacterIds = placedCharacterIds ?? {};

  /// The cells each character can still be on.
  final CharacterOptions options;

  /// The cells a character can be on at all.
  final List<CellPosition> occupiableCells;

  final Map<int, Map<CellPosition, Set<SolverStep>>>
  _exclusionOriginsByCharacterId;

  final Set<int> _placedCharacterIds;

  /// An independent copy to try assumptions on.
  ReasoningState copy() => ReasoningState(
    options: {
      for (final MapEntry(:key, :value) in options.entries) key: {...value},
    },
    occupiableCells: occupiableCells,
    exclusionOriginsByCharacterId: {
      for (final MapEntry(:key, :value)
          in _exclusionOriginsByCharacterId.entries)
        key: {
          for (final MapEntry(key: cell, value: steps) in value.entries)
            cell: {...steps},
        },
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

  /// The logged steps that excluded any cell of [characterIds].
  Set<SolverStep> originsOf(Iterable<int> characterIds) => {
    for (final characterId in characterIds)
      for (final steps
          in (_exclusionOriginsByCharacterId[characterId] ?? const {}).values)
        ...steps,
  };

  /// A copy of [options] with every cell restored whose exclusion origins
  /// include any step in [droppedPremises].
  CharacterOptions optionsRestoringPremises(Set<SolverStep> droppedPremises) =>
      {
        for (final MapEntry(key: characterId, value: cells) in options.entries)
          characterId: {
            ...cells,
            for (final MapEntry(key: cell, value: origins)
                in (_exclusionOriginsByCharacterId[characterId] ?? const {})
                    .entries)
              if (origins.any(droppedPremises.contains)) cell,
          },
      };

  /// Rules out [cells] for [characterId] and attributes each newly excluded
  /// cell to [origins].
  void excludeCells(
    int characterId,
    Set<CellPosition> cells,
    Set<SolverStep> origins,
  ) {
    final currentOptions = options[characterId];
    if (currentOptions == null) return;
    final newlyExcluded = currentOptions.intersection(cells);
    if (newlyExcluded.isEmpty) return;
    currentOptions.removeAll(newlyExcluded);
    final originsByCell = _exclusionOriginsByCharacterId.putIfAbsent(
      characterId,
      () => {},
    );
    for (final cell in newlyExcluded) {
      originsByCell[cell] = {...origins};
    }
  }

  /// Rules out the cells that placing [placedCharacterId] blocks for everyone
  /// else, attributing each newly excluded cell to [origins].
  void propagatePlacement(int placedCharacterId, Set<SolverStep> origins) {
    final cells = options[placedCharacterId];
    if (cells == null || cells.length != 1) return;
    if (!_placedCharacterIds.add(placedCharacterId)) return;
    final blockedCells = findCellsBlockedByEveryOption(occupiableCells, cells);
    for (final otherId in options.keys) {
      if (otherId == placedCharacterId) continue;
      excludeCells(otherId, blockedCells, origins);
    }
  }

  /// Rules out the cells that newly placed characters block for everyone
  /// else, attributing each newly excluded cell to the origins of the placed
  /// character.
  void propagatePlacements() {
    var hasChanged = true;
    while (hasChanged) {
      hasChanged = false;
      for (final MapEntry(key: placedId, value: cells) in options.entries) {
        if (cells.length != 1 || _placedCharacterIds.contains(placedId)) {
          continue;
        }
        hasChanged = true;
        propagatePlacement(placedId, originsOf([placedId]));
      }
    }
  }

  /// Assumes [characterId] is on [cell] and applies what that places.
  void assume(int characterId, CellPosition cell) {
    options[characterId] = {cell};
    _exclusionOriginsByCharacterId.remove(characterId);
    propagatePlacements();
  }
}
