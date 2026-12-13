import 'dart:async';

import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

final class PuzzleSolverStub {
  SolverResult result = const SolverResult(
    status: SolverStatus.none,
    solutions: [],
    steps: [],
  );

  Completer<SolverResult>? pendingResult;

  final List<Puzzle> solvedPuzzles = [];

  Future<SolverResult> solve(Puzzle puzzle) async {
    solvedPuzzles.add(puzzle);
    return pendingResult?.future ?? result;
  }
}
