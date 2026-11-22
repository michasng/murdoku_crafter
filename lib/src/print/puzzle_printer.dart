import '../domain/index.dart';

/// Prints puzzles on paper.
abstract interface class PuzzlePrinter {
  /// Prints [puzzle]; completes when the print dialog closes, whether the
  /// user printed or cancelled, and throws if printing fails.
  Future<void> printPuzzle(Puzzle puzzle);
}
