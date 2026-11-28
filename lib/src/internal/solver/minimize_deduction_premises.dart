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
  final droppedPremises = <SolverStep>{};
  final requiredPremises = <SolverStep>{};
  for (final premise in candidatePremises) {
    final trialOptions = state.optionsRestoringPremises({
      ...droppedPremises,
      premise,
    });
    if (_stillExcludes(
      rule,
      context,
      trialOptions,
      characterId,
      excludedCells,
    )) {
      droppedPremises.add(premise);
    } else {
      requiredPremises.add(premise);
    }
  }
  return requiredPremises;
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
