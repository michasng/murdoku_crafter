import '../domain/index.dart';

abstract interface class PuzzlePrinter {
  // Also completes when the user cancels, so completion does not imply printing.
  Future<void> printPuzzle(Puzzle puzzle);
}
