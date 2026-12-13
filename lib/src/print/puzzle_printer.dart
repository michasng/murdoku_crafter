import '../domain/index.dart';
import 'run_batch_print.dart';

abstract interface class PuzzlePrinter {
  // Also completes when the user cancels, so completion does not imply printing.
  Future<void> printPuzzle(Puzzle puzzle);

  // Prints in the given order; also completes when the user cancels.
  Future<void> printPuzzles(
    List<Puzzle> puzzles, {
    required void Function(PrintProgress progress) onProgress,
  });
}
