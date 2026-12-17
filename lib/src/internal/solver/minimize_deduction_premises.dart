import '../../domain/index.dart';
import '../../solver/solver_step.dart';
import 'deduction_rule.dart';
import 'reasoning_state.dart';
import 'solver_context.dart';

Set<SolverStep> minimizeDeductionPremises({
  required SolverContext context,
  required ReasoningState state,
  required DeductionRule rule,
  required Map<int, Set<CellPosition>> excludedCellsByCharacterId,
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
      excludedCellsByCharacterId,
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
  Map<int, Set<CellPosition>> excludedCellsByCharacterId,
) {
  final trialExcludedByCharacterId = <int, Set<CellPosition>>{};
  for (final deduction in rule.deduce(context, options)) {
    for (final MapEntry(key: characterId, value: cells)
        in deduction.excludedCellsByCharacterId.entries) {
      trialExcludedByCharacterId
          .putIfAbsent(characterId, () => {})
          .addAll(cells);
    }
  }
  return excludedCellsByCharacterId.entries.every(
    (entry) => (trialExcludedByCharacterId[entry.key] ?? const {}).containsAll(
      entry.value,
    ),
  );
}
