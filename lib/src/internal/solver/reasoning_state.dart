import '../../domain/index.dart';
import '../../solver/condition_reference.dart';
import '../../solver/solver_step.dart';
import 'find_cells_blocked_by_every_option.dart';

final class ReasoningState {
  ReasoningState({
    required this.options,
    required this.occupiableCells,
    Map<int, Map<CellPosition, Set<SolverStep>>>? exclusionOriginsByPersonId,
    Map<int, Map<CellPosition, Set<ConditionReference>>>?
    conditionOriginsByPersonId,
    Set<int>? placedPersonIds,
  }) : _exclusionOriginsByPersonId = exclusionOriginsByPersonId ?? {},
       _conditionOriginsByPersonId = conditionOriginsByPersonId ?? {},
       _placedPersonIds = placedPersonIds ?? {};

  final PersonOptions options;

  final List<CellPosition> occupiableCells;

  final Map<int, Map<CellPosition, Set<SolverStep>>>
  _exclusionOriginsByPersonId;

  final Map<int, Map<CellPosition, Set<ConditionReference>>>
  _conditionOriginsByPersonId;

  final Set<int> _placedPersonIds;

  ReasoningState copy() => ReasoningState(
    options: {
      for (final MapEntry(:key, :value) in options.entries) key: {...value},
    },
    occupiableCells: occupiableCells,
    exclusionOriginsByPersonId: {
      for (final MapEntry(:key, :value) in _exclusionOriginsByPersonId.entries)
        key: {
          for (final MapEntry(key: cell, value: steps) in value.entries)
            cell: {...steps},
        },
    },
    conditionOriginsByPersonId: {
      for (final MapEntry(:key, :value) in _conditionOriginsByPersonId.entries)
        key: {
          for (final MapEntry(key: cell, value: conditions) in value.entries)
            cell: {...conditions},
        },
    },
    placedPersonIds: {..._placedPersonIds},
  );

  int? get stuckPersonId {
    for (final MapEntry(:key, :value) in options.entries) {
      if (value.isEmpty) return key;
    }
    return null;
  }

  List<int> get undecidedPersonIds => [
    for (final MapEntry(:key, :value) in options.entries)
      if (value.length > 1) key,
  ];

  Set<SolverStep> originsOf(Iterable<int> personIds) => {
    for (final personId in personIds)
      for (final steps
          in (_exclusionOriginsByPersonId[personId] ?? const {}).values)
        ...steps,
  };

  Set<ConditionReference> conditionOriginsOf(Iterable<int> personIds) => {
    for (final personId in personIds)
      for (final conditions
          in (_conditionOriginsByPersonId[personId] ?? const {}).values)
        ...conditions,
  };

  PersonOptions optionsRestoringPremises(Set<SolverStep> droppedPremises) => {
    for (final MapEntry(key: personId, value: cells) in options.entries)
      personId: {
        ...cells,
        for (final MapEntry(key: cell, value: origins)
            in (_exclusionOriginsByPersonId[personId] ?? const {}).entries)
          if (origins.any(droppedPremises.contains)) cell,
      },
  };

  void excludeCells(
    int personId,
    Set<CellPosition> cells,
    Set<SolverStep> origins, {
    Set<ConditionReference> conditionOrigins = const {},
  }) {
    final currentOptions = options[personId];
    if (currentOptions == null) return;
    final newlyExcluded = currentOptions.intersection(cells);
    if (newlyExcluded.isEmpty) return;
    currentOptions.removeAll(newlyExcluded);
    final originsByCell = _exclusionOriginsByPersonId.putIfAbsent(
      personId,
      () => {},
    );
    final conditionOriginsByCell = _conditionOriginsByPersonId.putIfAbsent(
      personId,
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
    int placedPersonId,
    Set<SolverStep> origins, {
    Set<ConditionReference> conditionOrigins = const {},
  }) {
    final cells = options[placedPersonId];
    if (cells == null || cells.length != 1) return;
    if (!_placedPersonIds.add(placedPersonId)) return;
    final blockedCells = findCellsBlockedByEveryOption(occupiableCells, cells);
    for (final otherId in options.keys) {
      if (otherId == placedPersonId) continue;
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
        if (cells.length != 1 || _placedPersonIds.contains(placedId)) {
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

  void assume(int personId, CellPosition cell) {
    options[personId] = {cell};
    _exclusionOriginsByPersonId.remove(personId);
    _conditionOriginsByPersonId.remove(personId);
    propagatePlacements();
  }
}
