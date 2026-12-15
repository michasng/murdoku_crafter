import '../domain/index.dart';
import 'cancellation_token.dart';
import 'solver_result.dart';

typedef PuzzleSolver = Future<SolverResult?> Function(
  Puzzle puzzle, {
  CancellationToken? cancellationToken,
});
