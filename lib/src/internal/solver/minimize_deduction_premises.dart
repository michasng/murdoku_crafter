import '../../domain/index.dart';
import '../../solver/solver_step.dart';
import 'deduction_rule.dart';
import 'reasoning_state.dart';
import 'solver_context.dart';

/// The subset of [candidatePremises] that [rule] actually relies on to rule
/// out [excludedCells] for [characterId] in [state].
///
/// Each candidate premise is tested by restoring the exclusions it introduced
/// in a copy of the current options and re-running [rule]; if [rule] still
/// rules out all of [excludedCells] for [characterId], that premise is
/// omitted.
Set<SolverStep> minimizeDeductionPremises({
  required SolverContext context,
  required ReasoningState state,
  required DeductionRule rule,
  required int characterId,
  required Set<CellPosition> excludedCells,
  required Set<SolverStep> candidatePremises,
}) {
  if (candidatePremises.isEmpty) return const {};
  var workingOptions = _copyOptions(state.options);
  final requiredPremises = <SolverStep>{};
  for (final premise in candidatePremises) {
    final trialOptions = _copyOptions(workingOptions);
    _restorePremiseExclusions(trialOptions, state, premise);
    if (_stillExcludes(
      rule,
      context,
      trialOptions,
      characterId,
      excludedCells,
    )) {
      workingOptions = trialOptions;
    } else {
      requiredPremises.add(premise);
    }
  }
  return requiredPremises;
}

CharacterOptions _copyOptions(CharacterOptions options) => {
  for (final MapEntry(:key, :value) in options.entries) key: {...value},
};

void _restorePremiseExclusions(
  CharacterOptions options,
  ReasoningState state,
  SolverStep premise,
) {
  for (final MapEntry(key: characterId, value: originsByCell)
      in state.exclusionOriginsByCharacterId.entries) {
    final characterOptions = options[characterId];
    if (characterOptions == null) continue;
    for (final MapEntry(key: cell, value: origins) in originsByCell.entries) {
      if (origins.contains(premise)) {
        characterOptions.add(cell);
      }
    }
  }
}

bool _stillExcludes(
  DeductionRule rule,
  SolverContext context,
  CharacterOptions options,
  int characterId,
  Set<CellPosition> excludedCells,
) {
  final trialExcluded = <CellPosition>{};
  for (final deduction in rule.deduce(context, options)) {
    if (deduction.characterId == characterId) {
      trialExcluded.addAll(deduction.excludedCells);
    }
  }
  return trialExcluded.containsAll(excludedCells);
}
