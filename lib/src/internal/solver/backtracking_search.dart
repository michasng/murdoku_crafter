import 'package:collection/collection.dart';

import '../../domain/index.dart';
import '../../solver/condition_reference.dart';
import '../../solver/solver_phase.dart';
import '../../solver/solver_step.dart';
import '../../solver/solver_step_kind.dart';
import 'deduction_rule.dart';
import 'freeze_cell_sets_by_character_id.dart';
import 'solver_context.dart';
import 'solver_progress_reporter.dart';
import 'solver_yielder.dart';

const _maximumSolutionCount = 2;

final class BacktrackingSearch {
  BacktrackingSearch({
    required this.context,
    required this.rules,
    SolverYielder? yielder,
    this.progressReporter,
  }) : _yielder = yielder ?? SolverYielder();

  final SolverContext context;

  final List<DeductionRule> rules;

  final SolverYielder _yielder;

  final SolverProgressReporter? progressReporter;

  final List<Solution> _solutions = [];
  final List<SolverStep> _steps = [];
  Map<int, Set<CellPosition>> _deducedOptionsByCharacterId = const {};
  Set<ConditionReference> _conflictingConditions = const {};

  List<Solution> get solutions => List.unmodifiable(_solutions);

  List<SolverStep> get steps => List.unmodifiable(_steps);

  Map<int, Set<CellPosition>> get deducedOptionsByCharacterId =>
      _deducedOptionsByCharacterId;

  Set<ConditionReference> get conflictingConditions => _conflictingConditions;

  Future<void> run() async {
    final occupiableCells = context.mapFacts.occupiableCells;
    final initialOptions = {
      for (final character in context.characters)
        character.id: {...occupiableCells},
    };
    _reportProgress(initialOptions, force: true);
    await _yielder.yieldIfNeeded();
    if (_yielder.cancelled) return;
    final conditionOriginsByCharacterId = <int, Set<ConditionReference>>{};
    final deduced = await _deduceUntilStable(
      initialOptions,
      conditionOriginsByCharacterId: conditionOriginsByCharacterId,
    );
    if (_yielder.cancelled) return;
    _deducedOptionsByCharacterId = freezeCellSetsByCharacterId(initialOptions);
    _reportProgress(
      initialOptions,
      deducedOptionsByCharacterId: _deducedOptionsByCharacterId,
      force: true,
    );
    if (!deduced) {
      final stuckCharacterId = initialOptions.keys.firstWhereOrNull(
        (characterId) => (initialOptions[characterId] ?? {}).isEmpty,
      );
      if (stuckCharacterId != null) {
        _conflictingConditions = Set.unmodifiable(
          conditionOriginsByCharacterId[stuckCharacterId] ?? const {},
        );
      }
      return;
    }
    await _branchOrRecordSolution(initialOptions);
  }

  bool get _isDone =>
      _solutions.length >= _maximumSolutionCount || _yielder.cancelled;

  Future<void> _search(CharacterOptions options) async {
    await _yielder.yieldIfNeeded();
    if (_yielder.cancelled) return;
    _reportProgress(options);
    if (!await _deduceUntilStable(options)) return;
    _reportProgress(options);
    await _branchOrRecordSolution(options);
  }

  Future<void> _branchOrRecordSolution(CharacterOptions options) async {
    final undecidedCharacterIds = options.keys
        .where((characterId) => (options[characterId] ?? {}).length > 1)
        .toList();
    if (undecidedCharacterIds.isEmpty) {
      _recordSolution(options);
      return;
    }
    final guessedCharacterId = undecidedCharacterIds.reduce(
      (best, characterId) =>
          _compareGuessPriority(options, characterId, best) < 0
          ? characterId
          : best,
    );
    for (final cell in [...?options[guessedCharacterId]]) {
      if (_isDone) return;
      final guessedOptions = {
        for (final MapEntry(key: characterId, value: cells) in options.entries)
          characterId: characterId == guessedCharacterId ? {cell} : {...cells},
      };
      _record(
        guessedOptions,
        kind: SolverStepKind.guess,
        characterId: guessedCharacterId,
        cells: {cell},
        title: [
          const TextSegment.plain('Annahme für '),
          TextSegment.bold(context.nameOf(guessedCharacterId)),
        ],
        subtitle: [
          TextSegment.bold(context.nameOf(guessedCharacterId)),
          const TextSegment.plain(' wird probeweise auf ein Feld gesetzt.'),
        ],
      );
      await _search(guessedOptions);
      if (_isDone) return;
      _record(
        options,
        kind: SolverStepKind.undo,
        characterId: guessedCharacterId,
        cells: {cell},
        title: const [TextSegment.plain('Annahme zurückgenommen')],
        subtitle: [
          const TextSegment.plain('Die Annahme für '),
          TextSegment.bold(context.nameOf(guessedCharacterId)),
          const TextSegment.plain(' ist ausgeschöpft.'),
        ],
      );
    }
  }

  // Clued characters go first on ties: guessing them lets their clue deduce
  // more.
  int _compareGuessPriority(
    CharacterOptions options,
    int firstCharacterId,
    int secondCharacterId,
  ) {
    final optionCountComparison = (options[firstCharacterId] ?? {}).length
        .compareTo((options[secondCharacterId] ?? {}).length);
    if (optionCountComparison != 0) return optionCountComparison;
    final firstHasClue = _hasClue(firstCharacterId);
    if (firstHasClue == _hasClue(secondCharacterId)) return 0;
    return firstHasClue ? -1 : 1;
  }

  bool _hasClue(int characterId) => context.characters.any(
    (character) =>
        character.id == characterId &&
        !character.isVictim &&
        character.clue.conditions.isNotEmpty,
  );

  Future<bool> _deduceUntilStable(
    CharacterOptions options, {
    Map<int, Set<ConditionReference>>? conditionOriginsByCharacterId,
  }) async {
    if (!_haveCellsLeft(options)) return false;
    var hasChanged = true;
    while (hasChanged) {
      hasChanged = false;
      for (final rule in rules) {
        await _yielder.yieldIfNeeded();
        if (_yielder.cancelled) return false;
        for (final deduction in rule.deduce(context, options)) {
          final excludedByCharacterId = deduction.effectiveExclusions(options);
          if (excludedByCharacterId.isEmpty) continue;
          if (conditionOriginsByCharacterId != null) {
            final origins = {
              ...deduction.sourceConditions,
              for (final readId in deduction.readCharacterIds)
                ...?conditionOriginsByCharacterId[readId],
            };
            if (origins.isNotEmpty) {
              for (final characterId in excludedByCharacterId.keys) {
                conditionOriginsByCharacterId
                    .putIfAbsent(characterId, () => {})
                    .addAll(origins);
              }
            }
          }
          for (final MapEntry(key: characterId, value: excludedCells)
              in excludedByCharacterId.entries) {
            options[characterId]?.removeAll(excludedCells);
          }
          hasChanged = true;
          _reportProgress(options);
          _record(
            options,
            kind: SolverStepKind.deduction,
            characterId: excludedByCharacterId.keys.singleOrNull,
            cells: {
              for (final cells in excludedByCharacterId.values) ...cells,
            },
            excludedCellsByCharacterId: excludedByCharacterId,
            title: deduction.title,
            subtitle: deduction.subtitle,
          );
          if (!_haveCellsLeft(options)) return false;
        }
      }
    }
    return true;
  }

  bool _haveCellsLeft(CharacterOptions options) {
    final stuckCharacterId = options.keys.firstWhereOrNull(
      (characterId) => (options[characterId] ?? {}).isEmpty,
    );
    if (stuckCharacterId == null) return true;
    _record(
      options,
      kind: SolverStepKind.contradiction,
      characterId: stuckCharacterId,
      cells: const {},
      title: const [TextSegment.plain('Widerspruch')],
      subtitle: [
        TextSegment.bold(context.nameOf(stuckCharacterId)),
        const TextSegment.plain(' hat kein mögliches Feld mehr.'),
      ],
    );
    return false;
  }

  void _recordSolution(CharacterOptions options) {
    _solutions.add(
      Solution({
        for (final MapEntry(key: characterId, value: cells) in options.entries)
          characterId: cells.single,
      }),
    );
    _record(
      options,
      kind: SolverStepKind.solution,
      characterId: null,
      cells: {for (final cells in options.values) ...cells},
      title: [TextSegment.plain('Lösung ${_solutions.length} gefunden')],
      subtitle: const [TextSegment.plain('Jede Person hat genau ein Feld.')],
    );
  }

  void _record(
    CharacterOptions options, {
    required SolverStepKind kind,
    required int? characterId,
    required Set<CellPosition> cells,
    Map<int, Set<CellPosition>> excludedCellsByCharacterId = const {},
    required List<TextSegment> title,
    required List<TextSegment> subtitle,
  }) {
    _steps.add(
      SolverStep(
        kind: kind,
        characterId: characterId,
        cells: Set.unmodifiable(cells),
        excludedCellsByCharacterId: freezeCellSetsByCharacterId(
          excludedCellsByCharacterId,
        ),
        title: title,
        subtitle: subtitle,
        optionsByCharacterId: freezeCellSetsByCharacterId(options),
      ),
    );
  }

  void _reportProgress(
    CharacterOptions options, {
    Map<int, Set<CellPosition>>? deducedOptionsByCharacterId,
    bool force = false,
  }) {
    if (_yielder.cancelled) return;
    progressReporter?.report(
      phase: SolverPhase.searching,
      positionsByCharacterId: () => {
        for (final MapEntry(key: characterId, value: cells) in options.entries)
          if (cells.length == 1) characterId: cells.single,
      },
      deducedOptionsByCharacterId: deducedOptionsByCharacterId,
      force: force,
    );
  }
}
