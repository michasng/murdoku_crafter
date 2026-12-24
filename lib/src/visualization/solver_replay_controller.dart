import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import '../solver/index.dart';

final class SolverReplayController extends ChangeNotifier {
  SolverReplayController({required this.puzzle, required this.result});

  final Puzzle puzzle;

  final SolverResult result;

  int _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;

  SolverStep? get currentStep => result.steps.elementAtOrNull(_selectedIndex);

  Map<CellPosition, Person> get placements {
    final placedIds = _placedPersonIds;
    return {
      for (final person in puzzle.persons)
        if (placedIds.contains(person.id))
          ?_optionsOf(person).singleOrNull: person,
    };
  }

  Set<CellPosition> get blockedCells =>
      findBlockedCells(puzzle, placements.keys.toSet());

  Set<CellPosition> get exclusionMarks {
    final step = currentStep;
    if (step == null) return const {};
    final placedPersonIds = {for (final person in placements.values) person.id};
    final possibleCells = {
      for (final MapEntry(key: personId, value: cells)
          in step.optionsByPersonId.entries)
        if (!placedPersonIds.contains(personId)) ...cells,
    };
    final unavailableCells = {...blockedCells, ...placements.keys};
    return {
      for (final position in puzzle.positions)
        if (_isOccupiable(puzzle.cellAt(position)) &&
            !possibleCells.contains(position) &&
            !unavailableCells.contains(position))
          position,
    };
  }

  Map<CellPosition, List<Person>> get candidateMarks {
    final step = currentStep;
    if (step == null || step.excludedCellsByPersonId.length > 1) {
      return const {};
    }
    final personId = step.personId;
    final person = puzzle.persons
        .where((person) => person.id == personId)
        .firstOrNull;
    if (person == null || _placedPersonIds.contains(person.id)) {
      return const {};
    }
    return {
      for (final position in _optionsOf(person)) position: [person],
    };
  }

  Set<CellPosition> get highlightedCells {
    final step = currentStep;
    if (step == null) return const {};
    return {
      ...step.cells,
      for (final cells in step.excludedCellsByPersonId.values) ...cells,
    };
  }

  void selectStep(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  Set<int> get _placedPersonIds {
    if (currentStep == null) return const {};
    final ids = <int>{};
    for (var index = 0; index <= _selectedIndex; index++) {
      final step = result.steps[index];
      final personId = step.personId;
      if (personId == null) continue;
      if (step.kind == SolverStepKind.placement ||
          step.kind == SolverStepKind.guess) {
        ids.add(personId);
      } else if (step.kind == SolverStepKind.undo) {
        ids.remove(personId);
      }
    }
    return ids;
  }

  Set<CellPosition> _optionsOf(Person person) =>
      currentStep?.optionsByPersonId[person.id] ?? const {};

  bool _isOccupiable(Cell cell) =>
      !cell.isEmpty && (cell.objectType?.isOccupiable ?? true);
}
