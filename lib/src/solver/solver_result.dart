import '../domain/index.dart';
import 'condition_reference.dart';
import 'solver_status.dart';
import 'solver_step.dart';
import 'solver_step_kind.dart';

final class SolverResult {
  const SolverResult({
    required this.status,
    required this.solutions,
    required this.steps,
    this.difficulty,
    this.deducedOptionsByCharacterId = const {},
    this.conflictingConditions = const {},
    this.redundantConditions = const {},
  });

  final SolverStatus status;

  final List<Solution> solutions;

  // Unique puzzles get a human-style route; otherwise the raw search is kept.
  final List<SolverStep> steps;

  final int? difficulty;

  final Map<int, Set<CellPosition>> deducedOptionsByCharacterId;

  final Set<ConditionReference> conflictingConditions;

  final Set<ConditionReference> redundantConditions;

  bool get assumptionsRequired => steps.any(
    (step) =>
        step.kind == SolverStepKind.hypothesis ||
        step.kind == SolverStepKind.guess,
  );
}
