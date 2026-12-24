import 'package:collection/collection.dart';

import '../../domain/index.dart';
import '../../solver/condition_reference.dart';
import '../../solver/solver_phase.dart';
import '../../solver/solver_step.dart';
import '../../solver/solver_step_kind.dart';
import 'deduction_rule.dart';
import 'freeze_cell_sets_by_person_id.dart';
import 'minimize_deduction_premises.dart';
import 'reasoning_state.dart';
import 'refutation.dart';
import 'solver_context.dart';
import 'solver_progress_reporter.dart';
import 'solver_yielder.dart';

// Mirrors how a person solves: hypotheses are tried only once deduction
// is stuck.
final class HumanLogBuilder {
  HumanLogBuilder({
    required this.context,
    required this.rules,
    required this.solution,
    SolverYielder? yielder,
    this.progressReporter,
  }) : _yielder = yielder ?? SolverYielder();

  final SolverContext context;

  final List<DeductionRule> rules;

  final Solution solution;

  final SolverYielder _yielder;

  final SolverProgressReporter? progressReporter;

  final List<SolverStep> _steps = [];

  final Set<int> _loggedPlacementIds = {};

  final Map<SolverStep, Set<ConditionReference>> _sourceConditionsByStep = {};

  Set<ConditionReference> _redundantConditions = const {};

  Set<ConditionReference> get redundantConditions => _redundantConditions;

  Future<List<SolverStep>> build() async {
    _steps.clear();
    _loggedPlacementIds.clear();
    _sourceConditionsByStep.clear();
    _redundantConditions = const {};
    final state = ReasoningState(
      options: {
        for (final person in context.persons)
          person.id: {...context.gridFacts.occupiableCells},
      },
      occupiableCells: context.gridFacts.occupiableCells,
    );
    _logPendingPlacements(state);
    _reportProgress(state, force: true);
    while (true) {
      await _yielder.yieldIfNeeded();
      if (_yielder.cancelled) return const [];
      await _deduceUntilStable(state, logged: true);
      if (_yielder.cancelled) return const [];
      _reportProgress(state);
      if (state.undecidedPersonIds.isEmpty) break;
      if (await _ruleOutByHypothesis(state)) continue;
      if (_yielder.cancelled) return const [];
      if (!_placeByTrial(state)) break;
    }
    _reportProgress(state, force: true);
    final orderedSteps = _orderByPlacement();
    _redundantConditions = _findRedundantConditions(orderedSteps);
    return _rebuildSnapshots(orderedSteps);
  }

  Set<ConditionReference> _findRedundantConditions(List<SolverStep> keptSteps) {
    final usedConditions = {
      for (final step in keptSteps) ...?_sourceConditionsByStep[step],
    };
    return Set.unmodifiable({
      for (final person in context.persons)
        if (!person.isVictim)
          for (var index = 0; index < person.clue.conditions.length; index++)
            if (!usedConditions.contains(
              ConditionReference(personId: person.id, conditionIndex: index),
            ))
              ConditionReference(personId: person.id, conditionIndex: index),
    });
  }

  List<SolverStep> _orderByPlacement() {
    final indexByStep = {
      for (var index = 0; index < _steps.length; index++) _steps[index]: index,
    };
    final remainingPlacements = [
      for (final step in _steps)
        if (step.kind == SolverStepKind.placement) step,
    ];
    final emitted = <SolverStep>{};
    final orderedSteps = <SolverStep>[];
    while (remainingPlacements.isNotEmpty) {
      var bestPlacement = remainingPlacements.first;
      var bestPrerequisites = _unemittedPrerequisitesOf(bestPlacement, emitted);
      var bestWeight = _totalDifficultyWeight(bestPrerequisites);
      for (final placement in remainingPlacements.skip(1)) {
        final prerequisites = _unemittedPrerequisitesOf(placement, emitted);
        final weight = _totalDifficultyWeight(prerequisites);
        if (prerequisites.length < bestPrerequisites.length ||
            (prerequisites.length == bestPrerequisites.length &&
                weight < bestWeight)) {
          bestPlacement = placement;
          bestPrerequisites = prerequisites;
          bestWeight = weight;
        }
      }
      final sortedPrerequisites = bestPrerequisites.sortedBy<num>(
        (step) => indexByStep[step] ?? 0,
      );
      for (final prerequisite in sortedPrerequisites) {
        if (emitted.add(prerequisite)) orderedSteps.add(prerequisite);
      }
      remainingPlacements.remove(bestPlacement);
      if (emitted.add(bestPlacement)) orderedSteps.add(bestPlacement);
    }
    return List.unmodifiable(orderedSteps);
  }

  int _totalDifficultyWeight(Iterable<SolverStep> steps) =>
      steps.fold(0, (sum, step) => sum + step.difficultyWeight);

  Set<SolverStep> _unemittedPrerequisitesOf(
    SolverStep step,
    Set<SolverStep> emitted,
  ) {
    final prerequisites = <SolverStep>{};
    final pending = [...step.premises];
    while (pending.isNotEmpty) {
      final premise = pending.removeLast();
      if (emitted.contains(premise) || !prerequisites.add(premise)) continue;
      pending.addAll(premise.premises);
    }
    return prerequisites;
  }

  // Unlogged runs only track which logged steps the options depend on.
  Future<bool> _deduceUntilStable(
    ReasoningState state, {
    required bool logged,
  }) async {
    if (state.stuckPersonId != null) return false;
    var hasChanged = true;
    while (hasChanged) {
      hasChanged = false;
      for (final rule in rules) {
        await _yielder.yieldIfNeeded();
        if (_yielder.cancelled) return false;
        for (final deduction in rule.deduce(context, state.options)) {
          await _yielder.yieldIfNeeded();
          if (_yielder.cancelled) return false;
          final excludedByPersonId = deduction.effectiveExclusions(
            state.options,
          );
          if (excludedByPersonId.isEmpty) continue;
          hasChanged = true;
          final candidatePremises = state.originsOf({
            ...excludedByPersonId.keys,
            ...deduction.readPersonIds,
          });
          if (logged) {
            final premises = minimizeDeductionPremises(
              context: context,
              state: state,
              rule: rule,
              excludedCellsByPersonId: excludedByPersonId,
              candidatePremises: candidatePremises,
            );
            final step = _buildStep(
              kind: SolverStepKind.deduction,
              personId: excludedByPersonId.keys.singleOrNull,
              cells: {for (final cells in excludedByPersonId.values) ...cells},
              excludedCellsByPersonId: excludedByPersonId,
              title: deduction.title,
              subtitle: deduction.subtitle,
              premises: premises,
              difficultyWeight: rule.difficultyWeight,
            );
            _logStep(
              state,
              step,
              excludedCellsByPersonId: excludedByPersonId,
              sourceConditions: deduction.sourceConditions,
            );
            _logPendingPlacements(state);
          } else {
            final candidateConditions = {
              ...state.conditionOriginsOf({
                ...excludedByPersonId.keys,
                ...deduction.readPersonIds,
              }),
              ...deduction.sourceConditions,
            };
            for (final MapEntry(key: personId, value: excludedCells)
                in excludedByPersonId.entries) {
              state.excludeCells(
                personId,
                excludedCells,
                candidatePremises,
                conditionOrigins: candidateConditions,
              );
            }
            state.propagatePlacements();
          }
          if (state.stuckPersonId != null) return false;
        }
      }
    }
    return true;
  }

  Future<bool> _ruleOutByHypothesis(ReasoningState state) async {
    const maximumHypothesisDepth = 2;
    for (var depth = 1; depth <= maximumHypothesisDepth; depth++) {
      final personIds = state.undecidedPersonIds.sortedBy<num>(
        (personId) => state.options[personId]?.length ?? 0,
      );
      for (final personId in personIds) {
        for (final cell in [...?state.options[personId]]) {
          await _yielder.yieldIfNeeded();
          if (_yielder.cancelled) return false;
          if (cell == solution.positionsByPersonId[personId]) continue;
          final assumed = state.copy()..assume(personId, cell);
          final refutation = await _refute(assumed, depth - 1);
          if (_yielder.cancelled) return false;
          if (refutation == null) continue;
          _ruleOut(state, personId, cell, refutation, depth);
          return true;
        }
      }
    }
    return false;
  }

  Future<Refutation?> _refute(
    ReasoningState assumed,
    int remainingDepth,
  ) async {
    await _yielder.yieldIfNeeded();
    if (_yielder.cancelled) return null;
    if (!await _deduceUntilStable(assumed, logged: false)) {
      if (_yielder.cancelled) return null;
      final stuckPersonId = assumed.stuckPersonId;
      if (stuckPersonId == null) return null;
      return (
        premises: assumed.originsOf([stuckPersonId]),
        sourceConditions: assumed.conditionOriginsOf([stuckPersonId]),
        stuckPersonId: stuckPersonId,
      );
    }
    if (remainingDepth == 0) return null;
    final undecidedPersonIds = assumed.undecidedPersonIds;
    if (undecidedPersonIds.isEmpty) return null;
    final branchedPersonId = undecidedPersonIds
        .sortedBy<num>((personId) => assumed.options[personId]?.length ?? 0)
        .firstOrNull;
    if (branchedPersonId == null) return null;
    final premises = {
      ...assumed.originsOf([branchedPersonId]),
    };
    final sourceConditions = {
      ...assumed.conditionOriginsOf([branchedPersonId]),
    };
    int? stuckPersonId;
    for (final cell in [...?assumed.options[branchedPersonId]]) {
      await _yielder.yieldIfNeeded();
      if (_yielder.cancelled) return null;
      final refutation = await _refute(
        assumed.copy()..assume(branchedPersonId, cell),
        remainingDepth - 1,
      );
      if (refutation == null) return null;
      premises.addAll(refutation.premises);
      sourceConditions.addAll(refutation.sourceConditions);
      stuckPersonId = refutation.stuckPersonId;
    }
    if (stuckPersonId == null) return null;
    return (
      premises: premises,
      sourceConditions: sourceConditions,
      stuckPersonId: stuckPersonId,
    );
  }

  void _ruleOut(
    ReasoningState state,
    int personId,
    CellPosition cell,
    Refutation refutation,
    int depth,
  ) {
    final step = _buildStep(
      kind: SolverStepKind.hypothesis,
      personId: personId,
      cells: {cell},
      excludedCellsByPersonId: {
        personId: {cell},
      },
      title: [
        TextSegment.bold(context.nameOf(personId)),
        const TextSegment.plain(' war nicht hier'),
      ],
      subtitle: [
        const TextSegment.plain('Wenn '),
        TextSegment.bold(context.nameOf(personId)),
        const TextSegment.plain(' hier stehen würde, hätte '),
        TextSegment.bold(context.nameOf(refutation.stuckPersonId)),
        const TextSegment.plain(' kein mögliches Feld mehr.'),
      ],
      premises: refutation.premises,
      difficultyWeight: depth * 10,
    );
    _logStep(
      state,
      step,
      excludedCellsByPersonId: {
        personId: {cell},
      },
      sourceConditions: refutation.sourceConditions,
    );
    _logPendingPlacements(state);
  }

  bool _placeByTrial(ReasoningState state) {
    final personId = state.undecidedPersonIds
        .sortedBy<num>((personId) => state.options[personId]?.length ?? 0)
        .firstOrNull;
    final cell = personId == null
        ? null
        : solution.positionsByPersonId[personId];
    final cells = personId == null ? null : state.options[personId];
    if (personId == null || cell == null || cells == null) return false;
    final excludedCells = cells.difference({cell});
    final step = _buildStep(
      kind: SolverStepKind.guess,
      personId: personId,
      cells: excludedCells,
      excludedCellsByPersonId: {personId: excludedCells},
      title: [
        TextSegment.bold(context.nameOf(personId)),
        const TextSegment.plain(' wurde durch Ausprobieren platziert'),
      ],
      subtitle: [
        const TextSegment.plain(
          'Keine Schlussfolgerung führte weiter, also wird ',
        ),
        TextSegment.bold(context.nameOf(personId)),
        const TextSegment.plain(' auf ein Feld gesetzt und geprüft.'),
      ],
      premises: const {},
      difficultyWeight: 50,
    );
    _logStep(state, step, excludedCellsByPersonId: {personId: excludedCells});
    _logPendingPlacements(state);
    return true;
  }

  void _logPendingPlacements(ReasoningState state) {
    while (true) {
      final personId = state.options.entries
          .where(
            (entry) =>
                entry.value.length == 1 &&
                !_loggedPlacementIds.contains(entry.key),
          )
          .map((entry) => entry.key)
          .firstOrNull;
      if (personId == null) return;
      _loggedPlacementIds.add(personId);
      final step = _buildStep(
        kind: SolverStepKind.placement,
        personId: personId,
        cells: const {},
        title: [
          TextSegment.bold(context.nameOf(personId)),
          const TextSegment.plain(' ist platziert'),
        ],
        subtitle: [
          const TextSegment.plain('Für '),
          TextSegment.bold(context.nameOf(personId)),
          const TextSegment.plain(' ist nur noch ein Feld möglich.'),
        ],
        premises: state.originsOf([personId]),
        difficultyWeight: 1,
      );
      _logStep(state, step);
      state.propagatePlacement(personId, {step});
      _reportProgress(state);
    }
  }

  // A single-cell person only counts as placed once logged, so each step
  // places at most one.
  Map<int, Set<CellPosition>> _shownOptions(
    ReasoningState state,
    Map<int, Set<CellPosition>> excludedCellsByPersonId, {
    required Set<int> placedPersonIds,
    required Map<int, Set<CellPosition>> shownOptionsByPersonId,
  }) => {
    for (final MapEntry(:key, :value) in state.options.entries)
      key: Set<CellPosition>.unmodifiable(
        switch (excludedCellsByPersonId[key]) {
          final excludedCells? => value.difference(excludedCells),
          null when value.length == 1 && !placedPersonIds.contains(key) =>
            shownOptionsByPersonId[key] ?? state.occupiableCells.toSet(),
          null => value,
        },
      ),
  };

  List<SolverStep> _rebuildSnapshots(List<SolverStep> orderedSteps) {
    final replayState = ReasoningState(
      options: {
        for (final person in context.persons)
          person.id: {...context.gridFacts.occupiableCells},
      },
      occupiableCells: context.gridFacts.occupiableCells,
    );
    final placedPersonIds = <int>{};
    final shownOptionsByPersonId = <int, Set<CellPosition>>{};
    final rebuiltByOriginal = <SolverStep, SolverStep>{};
    final rebuiltSteps = <SolverStep>[];
    for (final step in orderedSteps) {
      final personId = step.personId;
      if (step.kind == SolverStepKind.placement && personId != null) {
        placedPersonIds.add(personId);
      }
      final optionsByPersonId = _shownOptions(
        replayState,
        step.excludedCellsByPersonId,
        placedPersonIds: placedPersonIds,
        shownOptionsByPersonId: shownOptionsByPersonId,
      );
      final rebuiltStep = SolverStep(
        kind: step.kind,
        personId: personId,
        cells: step.cells,
        excludedCellsByPersonId: step.excludedCellsByPersonId,
        title: step.title,
        subtitle: step.subtitle,
        optionsByPersonId: Map.unmodifiable(optionsByPersonId),
        premises: List.unmodifiable([
          for (final premise in step.premises) ?rebuiltByOriginal[premise],
        ]),
        difficultyWeight: step.difficultyWeight,
      );
      shownOptionsByPersonId.addAll(rebuiltStep.optionsByPersonId);
      rebuiltByOriginal[step] = rebuiltStep;
      rebuiltSteps.add(rebuiltStep);
      for (final MapEntry(key: excludedPersonId, value: excludedCells)
          in step.excludedCellsByPersonId.entries) {
        replayState.excludeCells(excludedPersonId, excludedCells, const {});
      }
      if (step.kind == SolverStepKind.placement && personId != null) {
        replayState.propagatePlacement(personId, const {});
      }
    }
    return List.unmodifiable(rebuiltSteps);
  }

  SolverStep _buildStep({
    required SolverStepKind kind,
    required int? personId,
    required Set<CellPosition> cells,
    Map<int, Set<CellPosition>> excludedCellsByPersonId = const {},
    required List<TextSegment> title,
    required List<TextSegment> subtitle,
    required Set<SolverStep> premises,
    required int difficultyWeight,
  }) => SolverStep(
    kind: kind,
    personId: personId,
    cells: Set.unmodifiable(cells),
    excludedCellsByPersonId: freezeCellSetsByPersonId(excludedCellsByPersonId),
    title: title,
    subtitle: subtitle,
    optionsByPersonId: const {},
    premises: List.unmodifiable(premises),
    difficultyWeight: difficultyWeight,
  );

  void _logStep(
    ReasoningState state,
    SolverStep step, {
    Map<int, Set<CellPosition>> excludedCellsByPersonId = const {},
    Set<ConditionReference> sourceConditions = const {},
  }) {
    _steps.add(step);
    if (sourceConditions.isNotEmpty) {
      _sourceConditionsByStep[step] = Set.unmodifiable(sourceConditions);
    }
    for (final MapEntry(key: personId, value: cells)
        in excludedCellsByPersonId.entries) {
      state.excludeCells(personId, cells, {step});
    }
  }

  void _reportProgress(ReasoningState state, {bool force = false}) {
    if (_yielder.cancelled) return;
    progressReporter?.report(
      phase: SolverPhase.buildingSolutionPath,
      positionsByPersonId: () => {
        for (final personId in _loggedPlacementIds)
          personId: ?state.options[personId]?.singleOrNull,
      },
      placedPersonCount: _loggedPlacementIds.length,
      totalPersonCount: context.persons.length,
      force: force,
    );
  }
}
