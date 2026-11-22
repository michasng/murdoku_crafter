import '../domain/index.dart';
import 'solver_result.dart';

/// Finds out how many solutions a puzzle has, e.g. [solvePuzzle] run in the
/// background.
typedef PuzzleSolver = Future<SolverResult> Function(Puzzle puzzle);
