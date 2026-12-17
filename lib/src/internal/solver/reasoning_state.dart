import '../../domain/index.dart';
import '../../solver/condition_reference.dart';
import '../../solver/solver_step.dart';
import 'find_cells_blocked_by_every_option.dart';

final class ReasoningState {
  ReasoningState({
    required this.options,
    required this.occupiableCells,
    Map<int, Map<CellPosition, Set<SolverStep>>>? exclusionOriginsByCharacterId,
    Map<int, Map<CellPosition, Set<ConditionReference>>>?
    conditionOriginsByCharacterId,
    Set<int>? placedCharacterIds,
  }) : _exclusionOriginsByCharacterId = exclusionOriginsByCharacterId ?? {},
       _conditionOriginsByCharacterId = conditionOriginsByCharacterId ?? {},
       _placedCharacterIds = placedCharacterIds ?? {};

  final CharacterOptions options;

  final List<CellPosition> occupiableCells;

  final Map<int, Map<CellPosition, Set<SolverStep>>>
  _exclusionOriginsByCharacterId;

  final Map<int, Map<CellPosition, Set<ConditionReference>>>
  _conditionOriginsByCharacterId;

  final Set<int> _placedCharacterIds;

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
    conditionOriginsByCharacterId: {
      for (final MapEntry(:key, :value)
          in _conditionOriginsByCharacterId.entries)
        key: {
          for (final MapEntry(key: cell, value: conditions) in value.entries)
            cell: {...conditions},
        },
    },
    placedCharacterIds: {..._placedCharacterIds},
  );

  int? get stuckCharacterId {
    for (final MapEntry(:key, :value) in options.entries) {
      if (value.isEmpty) return key;
    }
    return null;
  }

  List<int> get undecidedCharacterIds => [
    for (final MapEntry(:key, :value) in options.entries)
      if (value.length > 1) key,
  ];

  Set<SolverStep> originsOf(Iterable<int> characterIds) => {
    for (final characterId in characterIds)
      for (final steps
          in (_exclusionOriginsByCharacterId[characterId] ?? const {}).values)
        ...steps,
  };

  Set<ConditionReference> conditionOriginsOf(Iterable<int> characterIds) => {
    for (final characterId in characterIds)
      for (final conditions
          in (_conditionOriginsByCharacterId[characterId] ?? const {}).values)
        ...conditions,
  };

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

  void excludeCells(
    int characterId,
    Set<CellPosition> cells,
    Set<SolverStep> origins, {
    Set<ConditionReference> conditionOrigins = const {},
  }) {
    final currentOptions = options[characterId];
    if (currentOptions == null) return;
    final newlyExcluded = currentOptions.intersection(cells);
    if (newlyExcluded.isEmpty) return;
    currentOptions.removeAll(newlyExcluded);
    final originsByCell = _exclusionOriginsByCharacterId.putIfAbsent(
      characterId,
      () => {},
    );
    final conditionOriginsByCell = _conditionOriginsByCharacterId.putIfAbsent(
      characterId,
      () => {},
    );
    for (final cell in newlyExcluded) {
      originsByCell[cell] = {...origins};
      if (conditionOrigins.isNotEmpty) {
        conditionOriginsByCell[cell] = {...conditionOrigins};
      }
    }
  }

  void propagatePlacement(
    int placedCharacterId,
    Set<SolverStep> origins, {
    Set<ConditionReference> conditionOrigins = const {},
  }) {
    final cells = options[placedCharacterId];
    if (cells == null || cells.length != 1) return;
    if (!_placedCharacterIds.add(placedCharacterId)) return;
    final blockedCells = findCellsBlockedByEveryOption(occupiableCells, cells);
    for (final otherId in options.keys) {
      if (otherId == placedCharacterId) continue;
      excludeCells(
        otherId,
        blockedCells,
        origins,
        conditionOrigins: conditionOrigins,
      );
    }
  }

  void propagatePlacements() {
    var hasChanged = true;
    while (hasChanged) {
      hasChanged = false;
      for (final MapEntry(key: placedId, value: cells) in options.entries) {
        if (cells.length != 1 || _placedCharacterIds.contains(placedId)) {
          continue;
        }
        hasChanged = true;
        propagatePlacement(
          placedId,
          originsOf([placedId]),
          conditionOrigins: conditionOriginsOf([placedId]),
        );
      }
    }
  }

  void assume(int characterId, CellPosition cell) {
    options[characterId] = {cell};
    _exclusionOriginsByCharacterId.remove(characterId);
    _conditionOriginsByCharacterId.remove(characterId);
    propagatePlacements();
  }
}
