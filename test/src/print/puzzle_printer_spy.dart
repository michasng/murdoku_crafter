import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/print/index.dart';

/// Records the puzzles it is asked to print.
class PuzzlePrinterSpy implements PuzzlePrinter {
  /// The puzzles printed so far.
  final printedPuzzles = <Puzzle>[];

  @override
  Future<void> printPuzzle(Puzzle puzzle) async => printedPuzzles.add(puzzle);
}
