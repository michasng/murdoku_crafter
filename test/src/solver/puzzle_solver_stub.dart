import 'dart:async';

import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

/// A solver that answers with [result] and remembers the puzzles it solved.
final class PuzzleSolverStub {
  /// The result returned for every puzzle.
  SolverResult result = const SolverResult(
    status: SolverStatus.none,
    solutions: [],
    steps: [],
  );

  /// When set, [solve] answers once it completes instead of with [result].
  Completer<SolverResult>? pendingResult;

  /// The puzzles passed to [solve], in order.
  final List<Puzzle> solvedPuzzles = [];

  /// Answers with [pendingResult] if set, otherwise with [result].
  Future<SolverResult> solve(Puzzle puzzle) async {
    solvedPuzzles.add(puzzle);
    return pendingResult?.future ?? result;
  }
}
