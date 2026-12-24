import 'package:collection/collection.dart';

import '../../domain/index.dart';
import '../../solver/condition_reference.dart';
import '../../solver/solver_phase.dart';
import '../../solver/solver_step.dart';
import '../../solver/solver_step_kind.dart';
import 'deduction_rule.dart';
import 'freeze_cell_sets_by_person_id.dart';
import 'solver_context.dart';
import 'solver_progress_reporter.dart';
import 'solver_yielder.dart';

final class BacktrackingSearch {
  BacktrackingSearch({
    required this.context,
    required this.rules,
    SolverYielder? yielder,
    this.progressReporter,
  }) : _yielder = yielder ?? SolverYielder();

  static const _maximumSolutionCount = 2;

  final SolverContext context;

  final List<DeductionRule> rules;

  final SolverYielder _yielder;

  final SolverProgressReporter? progressReporter;

  final List<Solution> _solutions = [];
  final List<SolverStep> _steps = [];
  Map<int, Set<CellPosition>> _deducedOptionsByPersonId = const {};
  Set<ConditionReference> _conflictingConditions = const {};

  List<Solution> get solutions => List.unmodifiable(_solutions);

  List<SolverStep> get steps => List.unmodifiable(_steps);

  Map<int, Set<CellPosition>> get deducedOptionsByPersonId =>
      _deducedOptionsByPersonId;

  Set<ConditionReference> get conflictingConditions => _conflictingConditions;

  Future<void> run() async {
    final occupiableCells = context.gridFacts.occupiableCells;
    final initialOptions = {
      for (final person in context.persons) person.id: {...occupiableCells},
    };
    _reportProgress(initialOptions, force: true);
    await _yielder.yieldIfNeeded();
    if (_yielder.cancelled) return;
    final conditionOriginsByPersonId = <int, Set<ConditionReference>>{};
    final deduced = await _deduceUntilStable(
      initialOptions,
      conditionOriginsByPersonId: conditionOriginsByPersonId,
    );
    if (_yielder.cancelled) return;
    _deducedOptionsByPersonId = freezeCellSetsByPersonId(initialOptions);
    _reportProgress(
      initialOptions,
      deducedOptionsByPersonId: _deducedOptionsByPersonId,
      force: true,
    );
    if (!deduced) {
      final stuckPersonId = initialOptions.keys.firstWhereOrNull(
        (personId) => (initialOptions[personId] ?? {}).isEmpty,
      );
      if (stuckPersonId != null) {
        _conflictingConditions = Set.unmodifiable(
          conditionOriginsByPersonId[stuckPersonId] ?? const {},
        );
      }
      return;
    }
    await _branchOrRecordSolution(initialOptions);
  }

  bool get _isDone =>
      _solutions.length >= _maximumSolutionCount || _yielder.cancelled;

  Future<void> _search(PersonOptions options) async {
    await _yielder.yieldIfNeeded();
    if (_yielder.cancelled) return;
    _reportProgress(options);
    if (!await _deduceUntilStable(options)) return;
    _reportProgress(options);
    await _branchOrRecordSolution(options);
  }

  Future<void> _branchOrRecordSolution(PersonOptions options) async {
    final undecidedPersonIds = options.keys
        .where((personId) => (options[personId] ?? {}).length > 1)
        .toList();
    if (undecidedPersonIds.isEmpty) {
      _recordSolution(options);
      return;
    }
    final guessedPersonId = undecidedPersonIds.reduce(
      (best, personId) =>
          _compareGuessPriority(options, personId, best) < 0 ? personId : best,
    );
    for (final cell in [...?options[guessedPersonId]]) {
      if (_isDone) return;
      final guessedOptions = {
        for (final MapEntry(key: personId, value: cells) in options.entries)
          personId: personId == guessedPersonId ? {cell} : {...cells},
      };
      _record(
        guessedOptions,
        kind: SolverStepKind.guess,
        personId: guessedPersonId,
        cells: {cell},
        title: [
          const TextSegment.plain('Annahme für '),
          TextSegment.bold(context.nameOf(guessedPersonId)),
        ],
        subtitle: [
          TextSegment.bold(context.nameOf(guessedPersonId)),
          const TextSegment.plain(' wird probeweise auf ein Feld gesetzt.'),
        ],
      );
      await _search(guessedOptions);
      if (_isDone) return;
      _record(
        options,
        kind: SolverStepKind.undo,
        personId: guessedPersonId,
        cells: {cell},
        title: const [TextSegment.plain('Annahme zurückgenommen')],
        subtitle: [
          const TextSegment.plain('Die Annahme für '),
          TextSegment.bold(context.nameOf(guessedPersonId)),
          const TextSegment.plain(' ist ausgeschöpft.'),
        ],
      );
    }
  }

  // Clued persons go first on ties: guessing them lets their clue deduce
  // more.
  int _compareGuessPriority(
    PersonOptions options,
    int firstPersonId,
    int secondPersonId,
  ) {
    final optionCountComparison = (options[firstPersonId] ?? {}).length
        .compareTo((options[secondPersonId] ?? {}).length);
    if (optionCountComparison != 0) return optionCountComparison;
    final firstHasClue = _hasClue(firstPersonId);
    if (firstHasClue == _hasClue(secondPersonId)) return 0;
    return firstHasClue ? -1 : 1;
  }

  bool _hasClue(int personId) => context.persons.any(
    (person) =>
        person.id == personId &&
        !person.isVictim &&
        person.clue.conditions.isNotEmpty,
  );

  Future<bool> _deduceUntilStable(
    PersonOptions options, {
    Map<int, Set<ConditionReference>>? conditionOriginsByPersonId,
  }) async {
    if (!_haveCellsLeft(options)) return false;
    var hasChanged = true;
    while (hasChanged) {
      hasChanged = false;
      for (final rule in rules) {
        await _yielder.yieldIfNeeded();
        if (_yielder.cancelled) return false;
        for (final deduction in rule.deduce(context, options)) {
          final excludedByPersonId = deduction.effectiveExclusions(options);
          if (excludedByPersonId.isEmpty) continue;
          if (conditionOriginsByPersonId != null) {
            final origins = {
              ...deduction.sourceConditions,
              for (final readId in deduction.readPersonIds)
                ...?conditionOriginsByPersonId[readId],
            };
            if (origins.isNotEmpty) {
              for (final personId in excludedByPersonId.keys) {
                conditionOriginsByPersonId
                    .putIfAbsent(personId, () => {})
                    .addAll(origins);
              }
            }
          }
          for (final MapEntry(key: personId, value: excludedCells)
              in excludedByPersonId.entries) {
            options[personId]?.removeAll(excludedCells);
          }
          hasChanged = true;
          _reportProgress(options);
          _record(
            options,
            kind: SolverStepKind.deduction,
            personId: excludedByPersonId.keys.singleOrNull,
            cells: {for (final cells in excludedByPersonId.values) ...cells},
            excludedCellsByPersonId: excludedByPersonId,
            title: deduction.title,
            subtitle: deduction.subtitle,
          );
          if (!_haveCellsLeft(options)) return false;
        }
      }
    }
    return true;
  }

  bool _haveCellsLeft(PersonOptions options) {
    final stuckPersonId = options.keys.firstWhereOrNull(
      (personId) => (options[personId] ?? {}).isEmpty,
    );
    if (stuckPersonId == null) return true;
    _record(
      options,
      kind: SolverStepKind.contradiction,
      personId: stuckPersonId,
      cells: const {},
      title: const [TextSegment.plain('Widerspruch')],
      subtitle: [
        TextSegment.bold(context.nameOf(stuckPersonId)),
        const TextSegment.plain(' hat kein mögliches Feld mehr.'),
      ],
    );
    return false;
  }

  void _recordSolution(PersonOptions options) {
    _solutions.add(
      Solution({
        for (final MapEntry(key: personId, value: cells) in options.entries)
          personId: cells.single,
      }),
    );
    _record(
      options,
      kind: SolverStepKind.solution,
      personId: null,
      cells: {for (final cells in options.values) ...cells},
      title: [TextSegment.plain('Lösung ${_solutions.length} gefunden')],
      subtitle: const [TextSegment.plain('Jede Person hat genau ein Feld.')],
    );
  }

  void _record(
    PersonOptions options, {
    required SolverStepKind kind,
    required int? personId,
    required Set<CellPosition> cells,
    Map<int, Set<CellPosition>> excludedCellsByPersonId = const {},
    required List<TextSegment> title,
    required List<TextSegment> subtitle,
  }) {
    _steps.add(
      SolverStep(
        kind: kind,
        personId: personId,
        cells: Set.unmodifiable(cells),
        excludedCellsByPersonId: freezeCellSetsByPersonId(
          excludedCellsByPersonId,
        ),
        title: title,
        subtitle: subtitle,
        optionsByPersonId: freezeCellSetsByPersonId(options),
      ),
    );
  }

  void _reportProgress(
    PersonOptions options, {
    Map<int, Set<CellPosition>>? deducedOptionsByPersonId,
    bool force = false,
  }) {
    if (_yielder.cancelled) return;
    progressReporter?.report(
      phase: SolverPhase.searching,
      positionsByPersonId: () => {
        for (final MapEntry(key: personId, value: cells) in options.entries)
          if (cells.length == 1) personId: cells.single,
      },
      deducedOptionsByPersonId: deducedOptionsByPersonId,
      force: force,
    );
  }
}
