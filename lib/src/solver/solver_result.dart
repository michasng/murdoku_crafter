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
  });

  /// How many solutions were found.
  final SolverStatus status;

  /// The solutions found: none, one, or the first two.
  final List<Solution> solutions;

  /// Every step taken, in order.
  final List<SolverStep> steps;
}
