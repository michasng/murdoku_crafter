import 'package:collection/collection.dart';

import '../../domain/index.dart';
import '../../solver/solver_phase.dart';
import '../../solver/solver_step.dart';
import '../../solver/solver_step_kind.dart';
import 'deduction_rule.dart';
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

  final Map<int, Set<CellPosition>> _shownOptionsByCharacterId = {};

  Future<List<SolverStep>> build() async {
    _steps.clear();
    _loggedPlacementIds.clear();
    _shownOptionsByCharacterId.clear();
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
      if (!await _yielder.yieldIfNeeded()) return const [];
      await _deduceUntilStable(state, logged: true);
      if (_yielder.cancelled) return const [];
      _reportProgress(state);
      if (state.undecidedCharacterIds.isEmpty) break;
      if (await _ruleOutByHypothesis(state)) continue;
      if (_yielder.cancelled) return const [];
      if (!_placeByTrial(state)) break;
    }
    _reportProgress(state, force: true);
    return _keepRelevant();
  }

  List<SolverStep> _keepRelevant() {
    final relevantSteps = <SolverStep>{};
    final pending = [
      for (final step in _steps)
        if (step.kind == SolverStepKind.placement) step,
    ];
    while (pending.isNotEmpty) {
      final step = pending.removeLast();
      if (relevantSteps.add(step)) pending.addAll(step.premises);
    }
    return List.unmodifiable(_steps.where(relevantSteps.contains));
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
        if (!await _yielder.yieldIfNeeded()) return false;
        for (final deduction in rule.deduce(context, state.options)) {
          if (!await _yielder.yieldIfNeeded()) return false;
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
              state,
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
            );
            _logPendingPlacements(state);
          } else {
            for (final MapEntry(key: characterId, value: excludedCells)
                in excludedByCharacterId.entries) {
              state.excludeCells(characterId, excludedCells, candidatePremises);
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
          if (!await _yielder.yieldIfNeeded()) return false;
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
    if (!await _yielder.yieldIfNeeded()) return null;
    if (!await _deduceUntilStable(assumed, logged: false)) {
      if (_yielder.cancelled) return null;
      final stuckCharacterId = assumed.stuckCharacterId;
      if (stuckCharacterId == null) return null;
      return (
        premises: assumed.originsOf([stuckCharacterId]),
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
    int? stuckCharacterId;
    for (final cell in [...?assumed.options[branchedCharacterId]]) {
      if (!await _yielder.yieldIfNeeded()) return null;
      final refutation = await _refute(
        assumed.copy()..assume(branchedCharacterId, cell),
        remainingDepth - 1,
      );
      if (refutation == null) return null;
      premises.addAll(refutation.premises);
      stuckCharacterId = refutation.stuckCharacterId;
    }
    if (stuckCharacterId == null) return null;
    return (premises: premises, stuckCharacterId: stuckCharacterId);
  }

  void _ruleOut(
    ReasoningState state,
    int characterId,
    CellPosition cell,
    Refutation refutation,
    int depth,
  ) {
    final step = _buildStep(
      state,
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
      state,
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
        state,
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
    Map<int, Set<CellPosition>> excludedCellsByCharacterId,
  ) => {
    for (final MapEntry(:key, :value) in state.options.entries)
      key: Set<CellPosition>.unmodifiable(
        switch (excludedCellsByCharacterId[key]) {
          final excludedCells? => value.difference(excludedCells),
          null when value.length == 1 && !_loggedPlacementIds.contains(key) =>
            _shownOptionsByCharacterId[key] ?? state.occupiableCells.toSet(),
          null => value,
        },
      ),
  };

  SolverStep _buildStep(
    ReasoningState state, {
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
    excludedCellsByCharacterId: Map.unmodifiable({
      for (final MapEntry(key: id, value: excluded)
          in excludedCellsByCharacterId.entries)
        id: Set<CellPosition>.unmodifiable(excluded),
    }),
    title: title,
    subtitle: subtitle,
    optionsByCharacterId: Map.unmodifiable(
      _shownOptions(state, excludedCellsByCharacterId),
    ),
    premises: List.unmodifiable(premises),
    difficultyWeight: difficultyWeight,
  );

  void _logStep(
    ReasoningState state,
    SolverStep step, {
    Map<int, Set<CellPosition>> excludedCellsByCharacterId = const {},
  }) {
    _shownOptionsByCharacterId.addAll(step.optionsByCharacterId);
    _steps.add(step);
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
