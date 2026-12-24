import '../../domain/index.dart';
import '../../solver/solver_step.dart';
import 'deduction_rule.dart';
import 'reasoning_state.dart';
import 'solver_context.dart';

Set<SolverStep> minimizeDeductionPremises({
  required SolverContext context,
  required ReasoningState state,
  required DeductionRule rule,
  required Map<int, Set<CellPosition>> excludedCellsByPersonId,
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
    if (_stillExcludes(rule, context, trialOptions, excludedCellsByPersonId)) {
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
  PersonOptions options,
  Map<int, Set<CellPosition>> excludedCellsByPersonId,
) {
  final trialExcludedByPersonId = <int, Set<CellPosition>>{};
  for (final deduction in rule.deduce(context, options)) {
    for (final MapEntry(key: personId, value: cells)
        in deduction.excludedCellsByPersonId.entries) {
      trialExcludedByPersonId.putIfAbsent(personId, () => {}).addAll(cells);
    }
  }
  return excludedCellsByPersonId.entries.every(
    (entry) => (trialExcludedByPersonId[entry.key] ?? const {}).containsAll(
      entry.value,
    ),
  );
}
