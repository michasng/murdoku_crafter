import '../domain/index.dart';
import '../internal/solver/backtracking_search.dart';
import '../internal/solver/condition_rule.dart';
import '../internal/solver/deduction_rule.dart';
import '../internal/solver/human_log_builder.dart';
import '../internal/solver/last_candidate_line_rule.dart';
import '../internal/solver/line_axis.dart';
import '../internal/solver/line_group_rule.dart';
import '../internal/solver/shared_blocking_rule.dart';
import '../internal/solver/single_placement_rule.dart';
import '../internal/solver/solver_context.dart';
import '../internal/solver/unique_rule.dart';
import 'solver_result.dart';
import 'solver_status.dart';

const List<DeductionRule> _deductionRules = [
  ConditionRule(),
  UniqueRule(),
  SinglePlacementRule(),
  SharedBlockingRule(),
  LastCandidateLineRule(LineAxis.row),
  LastCandidateLineRule(LineAxis.column),
  LineGroupRule(LineAxis.row),
  LineGroupRule(LineAxis.column),
];

final List<DeductionRule> _humanRules = [
  for (final rule in _deductionRules)
    if (rule is! SinglePlacementRule) rule,
];

// Stops at two solutions: finding a second already rules out uniqueness.
SolverResult solvePuzzle(Puzzle puzzle) {
  final context = SolverContext(puzzle);
  final search = BacktrackingSearch(context: context, rules: _deductionRules)
    ..run();
  final solutions = search.solutions;
  final solution = solutions.singleOrNull;
  final steps = solution == null
      ? search.steps
      : HumanLogBuilder(
          context: context,
          rules: _humanRules,
          solution: solution,
        ).build();
  return SolverResult(
    status: switch (solutions.length) {
      0 => SolverStatus.none,
      1 => SolverStatus.unique,
      _ => SolverStatus.multiple,
    },
    solutions: solutions,
    steps: steps,
    difficulty: solution == null
        ? null
        : steps.fold<int>(0, (sum, step) => sum + step.difficultyWeight),
  );
}
