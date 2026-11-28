import 'package:collection/collection.dart';

import '../../domain/index.dart';
import '../../solver/solver_step.dart';
import '../../solver/solver_step_kind.dart';
import 'deduction_rule.dart';
import 'minimize_deduction_premises.dart';
import 'reasoning_state.dart';
import 'refutation.dart';
import 'solver_context.dart';

const _maximumHypothesisDepth = 2;
const _hypothesisWeightPerDepth = 10;
const _guessWeight = 50;
const _placementWeight = 1;

/// Builds the log of how a person would solve a puzzle with a known
/// [solution]: deduces until stuck, then rules cells out by hypotheses of
/// growing depth, and places a person by trial only as a last resort.
final class HumanLogBuilder {
  /// Creates a builder for [context]'s puzzle using [rules].
  HumanLogBuilder({
    required this.context,
    required this.rules,
    required this.solution,
  });

  /// The puzzle being solved and its facts.
  final SolverContext context;

  /// The rules applied while deducing, in order.
  final List<DeductionRule> rules;

  /// The puzzle's only solution.
  final Solution solution;

  final List<SolverStep> _steps = [];

  final Set<int> _loggedPlacementIds = {};

  final Map<int, Set<CellPosition>> _shownOptionsByCharacterId = {};

  /// The steps some placement relies on, in order, ending with every person
  /// placed.
  List<SolverStep> build() {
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
    while (true) {
      _deduceUntilStable(state, logged: true);
      if (state.undecidedCharacterIds.isEmpty) break;
      if (_ruleOutByHypothesis(state)) continue;
      if (!_placeByTrial(state)) break;
    }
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

  /// Applies the rules to [state] until none changes anything; returns
  /// whether every character still has a cell left. Steps are only logged
  /// when [logged]; otherwise the state just remembers which logged steps
  /// its options rely on.
  bool _deduceUntilStable(ReasoningState state, {required bool logged}) {
    if (state.stuckCharacterId != null) return false;
    var hasChanged = true;
    while (hasChanged) {
      hasChanged = false;
      for (final rule in rules) {
        for (final deduction in rule.deduce(context, state.options)) {
          final cells = state.options[deduction.characterId] ?? {};
          final excludedCells = cells.intersection(deduction.excludedCells);
          if (excludedCells.isEmpty) continue;
          hasChanged = true;
          final candidatePremises = state.originsOf({
            deduction.characterId,
            ...deduction.readCharacterIds,
          });
          final premises = minimizeDeductionPremises(
            context: context,
            state: state,
            rule: rule,
            characterId: deduction.characterId,
            excludedCells: excludedCells,
            candidatePremises: candidatePremises,
          );
          if (logged) {
            final step = _buildStep(
              state,
              kind: SolverStepKind.deduction,
              characterId: deduction.characterId,
              cells: excludedCells,
              title: deduction.title,
              subtitle: deduction.subtitle,
              premises: premises,
              difficultyWeight: rule.difficultyWeight,
            );
            _logStep(state, step, characterId: deduction.characterId);
            _logPendingPlacements(state);
          } else {
            state.excludeCells(deduction.characterId, excludedCells, premises);
            state.propagatePlacements();
          }
          if (state.stuckCharacterId != null) return false;
        }
      }
    }
    return true;
  }

  bool _ruleOutByHypothesis(ReasoningState state) {
    for (var depth = 1; depth <= _maximumHypothesisDepth; depth++) {
      final characterIds = state.undecidedCharacterIds.sortedBy<num>(
        (characterId) => state.options[characterId]?.length ?? 0,
      );
      for (final characterId in characterIds) {
        for (final cell in [...?state.options[characterId]]) {
          if (cell == solution.positionsByCharacterId[characterId]) continue;
          final assumed = state.copy()..assume(characterId, cell);
          final refutation = _refute(assumed, depth - 1);
          if (refutation == null) continue;
          _ruleOut(state, characterId, cell, refutation, depth);
          return true;
        }
      }
    }
    return false;
  }

  /// Whether deducing from [assumed], and if need be assuming more up to
  /// [remainingDepth] times, always ends in a contradiction.
  Refutation? _refute(ReasoningState assumed, int remainingDepth) {
    if (!_deduceUntilStable(assumed, logged: false)) {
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
      final refutation = _refute(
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
    _logStep(state, step, characterId: characterId);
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
    _logStep(state, step, characterId: characterId);
    _logPendingPlacements(state);
    return true;
  }

  /// Logs a step for every person that has a single cell left but whose
  /// placement is not logged yet, one at a time.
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
      _logStep(state, step, characterId: characterId);
      state.propagatePlacement(characterId, {step});
    }
  }

  /// The options as shown after a step: a person with a single cell left
  /// only counts as placed once their placement is logged or a step
  /// narrows them itself, so that no step places more than one person.
  Map<int, Set<CellPosition>> _shownOptions(
    ReasoningState state,
    int stepCharacterId,
    Set<CellPosition> excludedCells,
  ) => {
    for (final MapEntry(:key, :value) in state.options.entries)
      key: Set<CellPosition>.unmodifiable(
        key == stepCharacterId
            ? value.difference(excludedCells)
            : value.length == 1 && !_loggedPlacementIds.contains(key)
            ? _shownOptionsByCharacterId[key] ?? state.occupiableCells.toSet()
            : value,
      ),
  };

  SolverStep _buildStep(
    ReasoningState state, {
    required SolverStepKind kind,
    required int characterId,
    required Set<CellPosition> cells,
    required List<TextSegment> title,
    required List<TextSegment> subtitle,
    required Set<SolverStep> premises,
    required int difficultyWeight,
  }) => SolverStep(
    kind: kind,
    characterId: characterId,
    cells: Set.unmodifiable(cells),
    title: title,
    subtitle: subtitle,
    optionsByCharacterId: Map.unmodifiable(
      _shownOptions(state, characterId, cells),
    ),
    premises: List.unmodifiable(premises),
    difficultyWeight: difficultyWeight,
  );

  void _logStep(
    ReasoningState state,
    SolverStep step, {
    required int characterId,
  }) {
    _shownOptionsByCharacterId.addAll(step.optionsByCharacterId);
    _steps.add(step);
    state.excludeCells(characterId, step.cells, {step});
  }
}
