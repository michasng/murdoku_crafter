import '../domain/index.dart';
import '../internal/solver/backtracking_search.dart';
import '../internal/solver/condition_rule.dart';
import '../internal/solver/deduction_rule.dart';
import '../internal/solver/human_log_builder.dart';
import '../internal/solver/last_candidate_line_rule.dart';
import '../internal/solver/line_axis.dart';
import '../internal/solver/line_group_rule.dart';
import '../internal/solver/relational_propagation_rule.dart';
import '../internal/solver/room_headcount_rule.dart';
import '../internal/solver/shared_blocking_rule.dart';
import '../internal/solver/single_placement_rule.dart';
import '../internal/solver/solver_context.dart';
import '../internal/solver/solver_progress_reporter.dart';
import '../internal/solver/solver_yielder.dart';
import '../internal/solver/unique_rule.dart';
import 'cancellation_token.dart';
import 'solver_progress.dart';
import 'solver_result.dart';
import 'solver_status.dart';

const List<DeductionRule> _deductionRules = [
  ConditionRule(),
  UniqueRule(),
  RelationalPropagationRule(),
  SinglePlacementRule(),
  SharedBlockingRule(),
  LastCandidateLineRule(LineAxis.row),
  LastCandidateLineRule(LineAxis.column),
  RoomHeadcountRule(),
  LineGroupRule(LineAxis.row),
  LineGroupRule(LineAxis.column),
];

final List<DeductionRule> _humanRules = [
  for (final rule in _deductionRules)
    if (rule is! SinglePlacementRule) rule,
];

// Stops at two solutions: finding a second already rules out uniqueness.
Future<SolverResult?> solvePuzzle(
  Puzzle puzzle, {
  CancellationToken? cancellationToken,
  void Function(SolverProgress progress)? onProgress,
}) async {
  final yielder = SolverYielder(cancellationToken: cancellationToken);
  if (yielder.cancelled) return null;
  final progressReporter = SolverProgressReporter(onProgress: onProgress);
  final context = SolverContext(puzzle);
  final search = BacktrackingSearch(
    context: context,
    rules: _deductionRules,
    yielder: yielder,
    progressReporter: progressReporter,
  );
  await search.run();
  if (yielder.cancelled) return null;
  final solutions = search.solutions;
  final solution = solutions.singleOrNull;
  final logBuilder = solution == null
      ? null
      : HumanLogBuilder(
          context: context,
          rules: _humanRules,
          solution: solution,
          yielder: yielder,
          progressReporter: progressReporter,
        );
  final steps = logBuilder == null ? search.steps : await logBuilder.build();
  if (yielder.cancelled) return null;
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
    deducedOptionsByCharacterId: search.deducedOptionsByCharacterId,
    conflictingConditions: search.conflictingConditions,
    redundantConditions: logBuilder?.redundantConditions ?? const {},
  );
}
