import '../domain/index.dart';
import 'solver_status.dart';
import 'solver_step.dart';

/// What the solver found for a puzzle.
final class SolverResult {
  /// Creates a result.
  const SolverResult({
    required this.status,
    required this.solutions,
    required this.steps,
    this.difficulty,
  });

  /// How many solutions were found.
  final SolverStatus status;

  /// The solutions found: none, one, or the first two.
  final List<Solution> solutions;

  /// The steps a person would take, if the puzzle has exactly one solution;
  /// otherwise every step the search took, in order.
  final List<SolverStep> steps;

  /// The sum of the steps' weights; null unless the puzzle has exactly one
  /// solution.
  final int? difficulty;
}
