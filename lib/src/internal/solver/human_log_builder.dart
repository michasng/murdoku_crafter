import 'package:collection/collection.dart';

import '../../domain/index.dart';
import '../../solver/condition_reference.dart';
import '../../solver/solver_phase.dart';
import '../../solver/solver_step.dart';
import '../../solver/solver_step_kind.dart';
import 'deduction_rule.dart';
import 'freeze_cell_sets_by_character_id.dart';
import 'minimize_deduction_premises.dart';
import 'reasoning_state.dart';
import 'refutation.dart';
import 'solver_context.dart';
import 'solver_progress_reporter.dart';
import 'solver_yielder.dart';

const _maximumHypothesisDepth = 2;
const _hypothesisWeightPerDepth = 10;
const _guessWeight = 50;
const _placementWeight = 1;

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
        for (final character in context.characters)
          character.id: {...context.mapFacts.occupiableCells},
      },
      occupiableCells: context.mapFacts.occupiableCells,
    );
    _logPendingPlacements(state);
    _reportProgress(state, force: true);
    while (true) {
      await _yielder.yieldIfNeeded();
      if (_yielder.cancelled) return const [];
      await _deduceUntilStable(state, logged: true);
      if (_yielder.cancelled) return const [];
      _reportProgress(state);
      if (state.undecidedCharacterIds.isEmpty) break;
      if (await _ruleOutByHypothesis(state)) continue;
      if (_yielder.cancelled) return const [];
      if (!_placeByTrial(state)) break;
    }
    _reportProgress(state, force: true);
    final orderedSteps = _orderByPlacement();
    _redundantConditions = _findRedundantConditions(orderedSteps);
    return _rebuildSnapshots(orderedSteps);
  }

  Set<ConditionReference> _findRedundantConditions(
    List<SolverStep> keptSteps,
  ) {
    final usedConditions = {
      for (final step in keptSteps) ...?_sourceConditionsByStep[step],
    };
    return Set.unmodifiable({
      for (final character in context.characters)
        if (!character.isVictim)
          for (var index = 0; index < character.clue.conditions.length; index++)
            if (!usedConditions.contains(
              ConditionReference(
                characterId: character.id,
                conditionIndex: index,
              ),
            ))
              ConditionReference(
                characterId: character.id,
                conditionIndex: index,
              ),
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
    if (state.stuckCharacterId != null) return false;
    var hasChanged = true;
    while (hasChanged) {
      hasChanged = false;
      for (final rule in rules) {
        await _yielder.yieldIfNeeded();
        if (_yielder.cancelled) return false;
        for (final deduction in rule.deduce(context, state.options)) {
          await _yielder.yieldIfNeeded();
          if (_yielder.cancelled) return false;
          final excludedByCharacterId = deduction.effectiveExclusions(
            state.options,
          );
          if (excludedByCharacterId.isEmpty) continue;
          hasChanged = true;
          final candidatePremises = state.originsOf({
            ...excludedByCharacterId.keys,
            ...deduction.readCharacterIds,
          });
          if (logged) {
            final premises = minimizeDeductionPremises(
              context: context,
              state: state,
              rule: rule,
              excludedCellsByCharacterId: excludedByCharacterId,
              candidatePremises: candidatePremises,
            );
            final step = _buildStep(
              kind: SolverStepKind.deduction,
              characterId: excludedByCharacterId.keys.singleOrNull,
              cells: {
                for (final cells in excludedByCharacterId.values) ...cells,
              },
              excludedCellsByCharacterId: excludedByCharacterId,
              title: deduction.title,
              subtitle: deduction.subtitle,
              premises: premises,
              difficultyWeight: rule.difficultyWeight,
            );
            _logStep(
              state,
              step,
              excludedCellsByCharacterId: excludedByCharacterId,
              sourceConditions: deduction.sourceConditions,
            );
            _logPendingPlacements(state);
          } else {
            final candidateConditions = {
              ...state.conditionOriginsOf({
                ...excludedByCharacterId.keys,
                ...deduction.readCharacterIds,
              }),
              ...deduction.sourceConditions,
            };
            for (final MapEntry(key: characterId, value: excludedCells)
                in excludedByCharacterId.entries) {
              state.excludeCells(
                characterId,
                excludedCells,
                candidatePremises,
                conditionOrigins: candidateConditions,
              );
            }
            state.propagatePlacements();
          }
          if (state.stuckCharacterId != null) return false;
        }
      }
    }
    return true;
  }

  Future<bool> _ruleOutByHypothesis(ReasoningState state) async {
    for (var depth = 1; depth <= _maximumHypothesisDepth; depth++) {
      final characterIds = state.undecidedCharacterIds.sortedBy<num>(
        (characterId) => state.options[characterId]?.length ?? 0,
      );
      for (final characterId in characterIds) {
        for (final cell in [...?state.options[characterId]]) {
          await _yielder.yieldIfNeeded();
          if (_yielder.cancelled) return false;
          if (cell == solution.positionsByCharacterId[characterId]) continue;
          final assumed = state.copy()..assume(characterId, cell);
          final refutation = await _refute(assumed, depth - 1);
          if (_yielder.cancelled) return false;
          if (refutation == null) continue;
          _ruleOut(state, characterId, cell, refutation, depth);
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
      final stuckCharacterId = assumed.stuckCharacterId;
      if (stuckCharacterId == null) return null;
      return (
        premises: assumed.originsOf([stuckCharacterId]),
        sourceConditions: assumed.conditionOriginsOf([stuckCharacterId]),
        stuckCharacterId: stuckCharacterId,
      );
    }
    if (remainingDepth == 0) return null;
    final undecidedCharacterIds = assumed.undecidedCharacterIds;
    if (undecidedCharacterIds.isEmpty) return null;
    final branchedCharacterId = undecidedCharacterIds
        .sortedBy<num>(
          (characterId) => assumed.options[characterId]?.length ?? 0,
        )
        .firstOrNull;
    if (branchedCharacterId == null) return null;
    final premises = {
      ...assumed.originsOf([branchedCharacterId]),
    };
    final sourceConditions = {
      ...assumed.conditionOriginsOf([branchedCharacterId]),
    };
    int? stuckCharacterId;
    for (final cell in [...?assumed.options[branchedCharacterId]]) {
      await _yielder.yieldIfNeeded();
      if (_yielder.cancelled) return null;
      final refutation = await _refute(
        assumed.copy()..assume(branchedCharacterId, cell),
        remainingDepth - 1,
      );
      if (refutation == null) return null;
      premises.addAll(refutation.premises);
      sourceConditions.addAll(refutation.sourceConditions);
      stuckCharacterId = refutation.stuckCharacterId;
    }
    if (stuckCharacterId == null) return null;
    return (
      premises: premises,
      sourceConditions: sourceConditions,
      stuckCharacterId: stuckCharacterId,
    );
  }

  void _ruleOut(
    ReasoningState state,
    int characterId,
    CellPosition cell,
    Refutation refutation,
    int depth,
  ) {
    final step = _buildStep(
      kind: SolverStepKind.hypothesis,
      characterId: characterId,
      cells: {cell},
      excludedCellsByCharacterId: {
        characterId: {cell},
      },
      title: [
        TextSegment.bold(context.nameOf(characterId)),
        const TextSegment.plain(' war nicht hier'),
      ],
      subtitle: [
        const TextSegment.plain('Wenn '),
        TextSegment.bold(context.nameOf(characterId)),
        const TextSegment.plain(' hier stehen würde, hätte '),
        TextSegment.bold(context.nameOf(refutation.stuckCharacterId)),
        const TextSegment.plain(' kein mögliches Feld mehr.'),
      ],
      premises: refutation.premises,
      difficultyWeight: depth * _hypothesisWeightPerDepth,
    );
    _logStep(
      state,
      step,
      excludedCellsByCharacterId: {
        characterId: {cell},
      },
      sourceConditions: refutation.sourceConditions,
    );
    _logPendingPlacements(state);
  }

  bool _placeByTrial(ReasoningState state) {
    final characterId = state.undecidedCharacterIds
        .sortedBy<num>((characterId) => state.options[characterId]?.length ?? 0)
        .firstOrNull;
    final cell = characterId == null
        ? null
        : solution.positionsByCharacterId[characterId];
    final cells = characterId == null ? null : state.options[characterId];
    if (characterId == null || cell == null || cells == null) return false;
    final excludedCells = cells.difference({cell});
    final step = _buildStep(
      kind: SolverStepKind.guess,
      characterId: characterId,
      cells: excludedCells,
      excludedCellsByCharacterId: {characterId: excludedCells},
      title: [
        TextSegment.bold(context.nameOf(characterId)),
        const TextSegment.plain(' wurde durch Ausprobieren platziert'),
      ],
      subtitle: [
        const TextSegment.plain(
          'Keine Schlussfolgerung führte weiter, also wird ',
        ),
        TextSegment.bold(context.nameOf(characterId)),
        const TextSegment.plain(' auf ein Feld gesetzt und geprüft.'),
      ],
      premises: const {},
      difficultyWeight: _guessWeight,
    );
    _logStep(
      state,
      step,
      excludedCellsByCharacterId: {characterId: excludedCells},
    );
    _logPendingPlacements(state);
    return true;
  }

  void _logPendingPlacements(ReasoningState state) {
    while (true) {
      final characterId = state.options.entries
          .where(
            (entry) =>
                entry.value.length == 1 &&
                !_loggedPlacementIds.contains(entry.key),
          )
          .map((entry) => entry.key)
          .firstOrNull;
      if (characterId == null) return;
      _loggedPlacementIds.add(characterId);
      final step = _buildStep(
        kind: SolverStepKind.placement,
        characterId: characterId,
        cells: const {},
        title: [
          TextSegment.bold(context.nameOf(characterId)),
          const TextSegment.plain(' ist platziert'),
        ],
        subtitle: [
          const TextSegment.plain('Für '),
          TextSegment.bold(context.nameOf(characterId)),
          const TextSegment.plain(' ist nur noch ein Feld möglich.'),
        ],
        premises: state.originsOf([characterId]),
        difficultyWeight: _placementWeight,
      );
      _logStep(state, step);
      state.propagatePlacement(characterId, {step});
      _reportProgress(state);
    }
  }

  // A single-cell person only counts as placed once logged, so each step
  // places at most one.
  Map<int, Set<CellPosition>> _shownOptions(
    ReasoningState state,
    Map<int, Set<CellPosition>> excludedCellsByCharacterId, {
    required Set<int> placedCharacterIds,
    required Map<int, Set<CellPosition>> shownOptionsByCharacterId,
  }) => {
    for (final MapEntry(:key, :value) in state.options.entries)
      key: Set<CellPosition>.unmodifiable(
        switch (excludedCellsByCharacterId[key]) {
          final excludedCells? => value.difference(excludedCells),
          null when value.length == 1 && !placedCharacterIds.contains(key) =>
            shownOptionsByCharacterId[key] ?? state.occupiableCells.toSet(),
          null => value,
        },
      ),
  };

  List<SolverStep> _rebuildSnapshots(List<SolverStep> orderedSteps) {
    final replayState = ReasoningState(
      options: {
        for (final character in context.characters)
          character.id: {...context.mapFacts.occupiableCells},
      },
      occupiableCells: context.mapFacts.occupiableCells,
    );
    final placedCharacterIds = <int>{};
    final shownOptionsByCharacterId = <int, Set<CellPosition>>{};
    final rebuiltByOriginal = <SolverStep, SolverStep>{};
    final rebuiltSteps = <SolverStep>[];
    for (final step in orderedSteps) {
      final characterId = step.characterId;
      if (step.kind == SolverStepKind.placement && characterId != null) {
        placedCharacterIds.add(characterId);
      }
      final optionsByCharacterId = _shownOptions(
        replayState,
        step.excludedCellsByCharacterId,
        placedCharacterIds: placedCharacterIds,
        shownOptionsByCharacterId: shownOptionsByCharacterId,
      );
      final rebuiltStep = SolverStep(
        kind: step.kind,
        characterId: characterId,
        cells: step.cells,
        excludedCellsByCharacterId: step.excludedCellsByCharacterId,
        title: step.title,
        subtitle: step.subtitle,
        optionsByCharacterId: Map.unmodifiable(optionsByCharacterId),
        premises: List.unmodifiable([
          for (final premise in step.premises) ?rebuiltByOriginal[premise],
        ]),
        difficultyWeight: step.difficultyWeight,
      );
      shownOptionsByCharacterId.addAll(rebuiltStep.optionsByCharacterId);
      rebuiltByOriginal[step] = rebuiltStep;
      rebuiltSteps.add(rebuiltStep);
      for (final MapEntry(key: excludedCharacterId, value: excludedCells)
          in step.excludedCellsByCharacterId.entries) {
        replayState.excludeCells(excludedCharacterId, excludedCells, const {});
      }
      if (step.kind == SolverStepKind.placement && characterId != null) {
        replayState.propagatePlacement(characterId, const {});
      }
    }
    return List.unmodifiable(rebuiltSteps);
  }

  SolverStep _buildStep({
    required SolverStepKind kind,
    required int? characterId,
    required Set<CellPosition> cells,
    Map<int, Set<CellPosition>> excludedCellsByCharacterId = const {},
    required List<TextSegment> title,
    required List<TextSegment> subtitle,
    required Set<SolverStep> premises,
    required int difficultyWeight,
  }) => SolverStep(
    kind: kind,
    characterId: characterId,
    cells: Set.unmodifiable(cells),
    excludedCellsByCharacterId: freezeCellSetsByCharacterId(
      excludedCellsByCharacterId,
    ),
    title: title,
    subtitle: subtitle,
    optionsByCharacterId: const {},
    premises: List.unmodifiable(premises),
    difficultyWeight: difficultyWeight,
  );

  void _logStep(
    ReasoningState state,
    SolverStep step, {
    Map<int, Set<CellPosition>> excludedCellsByCharacterId = const {},
    Set<ConditionReference> sourceConditions = const {},
  }) {
    _steps.add(step);
    if (sourceConditions.isNotEmpty) {
      _sourceConditionsByStep[step] = Set.unmodifiable(sourceConditions);
    }
    for (final MapEntry(key: characterId, value: cells)
        in excludedCellsByCharacterId.entries) {
      state.excludeCells(characterId, cells, {step});
    }
  }

  void _reportProgress(ReasoningState state, {bool force = false}) {
    if (_yielder.cancelled) return;
    progressReporter?.report(
      phase: SolverPhase.buildingSolutionPath,
      positionsByCharacterId: () => {
        for (final characterId in _loggedPlacementIds)
          characterId: ?state.options[characterId]?.singleOrNull,
      },
      placedPersonCount: _loggedPlacementIds.length,
      totalPersonCount: context.characters.length,
      force: force,
    );
  }
}
