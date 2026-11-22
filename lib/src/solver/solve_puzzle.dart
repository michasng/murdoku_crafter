import '../domain/index.dart';
import '../internal/solver/backtracking_search.dart';
import '../internal/solver/deduction_rule.dart';
import '../internal/solver/placement_consistency_rule.dart';
import '../internal/solver/solver_context.dart';
import 'solver_result.dart';
import 'solver_status.dart';

const List<DeductionRule> _deductionRules = [PlacementConsistencyRule()];

/// Finds out whether [puzzle] has no, exactly one or several solutions,
/// returning up to two of them and every step taken.
SolverResult solvePuzzle(Puzzle puzzle) {
  final search = BacktrackingSearch(
    context: SolverContext(puzzle),
    rules: _deductionRules,
  )..run();
  final solutions = search.solutions;
  return SolverResult(
    status: switch (solutions.length) {
      0 => SolverStatus.none,
      1 => SolverStatus.unique,
      _ => SolverStatus.multiple,
    },
    solutions: solutions,
    steps: search.steps,
  );
}
