import '../domain/index.dart';
import 'solver_result.dart';

typedef PuzzleSolver = Future<SolverResult> Function(Puzzle puzzle);
