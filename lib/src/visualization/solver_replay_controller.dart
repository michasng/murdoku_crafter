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

  Map<CellPosition, Character> get placements {
    final placedIds = _placedCharacterIds;
    return {
      for (final character in puzzle.characters)
        if (placedIds.contains(character.id))
          ?_optionsOf(character).singleOrNull: character,
    };
  }

  Set<CellPosition> get blockedCells =>
      findBlockedCells(puzzle, placements.keys.toSet());

  Set<CellPosition> get exclusionMarks {
    final step = currentStep;
    if (step == null) return const {};
    final placedCharacterIds = {
      for (final character in placements.values) character.id,
    };
    final possibleCells = {
      for (final MapEntry(key: characterId, value: cells)
          in step.optionsByCharacterId.entries)
        if (!placedCharacterIds.contains(characterId)) ...cells,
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

  Map<CellPosition, List<Character>> get candidateMarks {
    final step = currentStep;
    if (step == null || step.excludedCellsByCharacterId.length > 1) {
      return const {};
    }
    final characterId = step.characterId;
    final character = puzzle.characters
        .where((character) => character.id == characterId)
        .firstOrNull;
    if (character == null || _placedCharacterIds.contains(character.id)) {
      return const {};
    }
    return {
      for (final position in _optionsOf(character)) position: [character],
    };
  }

  Set<CellPosition> get highlightedCells {
    final step = currentStep;
    if (step == null) return const {};
    return {
      ...step.cells,
      for (final cells in step.excludedCellsByCharacterId.values) ...cells,
    };
  }

  void selectStep(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  Set<int> get _placedCharacterIds {
    if (currentStep == null) return const {};
    final ids = <int>{};
    for (var index = 0; index <= _selectedIndex; index++) {
      final step = result.steps[index];
      final characterId = step.characterId;
      if (characterId == null) continue;
      if (step.kind == SolverStepKind.placement ||
          step.kind == SolverStepKind.guess) {
        ids.add(characterId);
      } else if (step.kind == SolverStepKind.undo) {
        ids.remove(characterId);
      }
    }
    return ids;
  }

  Set<CellPosition> _optionsOf(Character character) =>
      currentStep?.optionsByCharacterId[character.id] ?? const {};

  bool _isOccupiable(Cell cell) =>
      !cell.isEmpty && (cell.objectType?.isOccupiable ?? true);
}
