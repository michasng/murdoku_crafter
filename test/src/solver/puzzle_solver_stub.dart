import 'dart:async';

import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

final class PuzzleSolverStub {
  SolverResult result = const SolverResult(
    status: SolverStatus.none,
    solutions: [],
    steps: [],
  );

  Completer<SolverResult?>? pendingResult;

  final List<Puzzle> solvedPuzzles = [];

  final List<CancellationToken?> cancellationTokens = [];

  final List<void Function(SolverProgress progress)?> progressCallbacks = [];

  Future<SolverResult?> solve(
    Puzzle puzzle, {
    CancellationToken? cancellationToken,
    void Function(SolverProgress progress)? onProgress,
  }) async {
    solvedPuzzles.add(puzzle);
    cancellationTokens.add(cancellationToken);
    progressCallbacks.add(onProgress);
    final resolved = await (pendingResult?.future ?? Future.value(result));
    if (cancellationToken?.cancelled ?? false) return null;
    return resolved;
  }
}
