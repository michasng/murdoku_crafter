import 'dart:async';

import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/print/index.dart';

/// Records the puzzles it is asked to print; can be held open or made to
/// fail.
class PuzzlePrinterSpy implements PuzzlePrinter {
  /// The puzzles printed so far.
  final printedPuzzles = <Puzzle>[];

  /// When set, printing waits for it to complete.
  Completer<void>? dialog;

  /// When set, printing throws it.
  Object? failure;

  @override
  Future<void> printPuzzle(Puzzle puzzle) async {
    printedPuzzles.add(puzzle);
    await dialog?.future;
    final error = failure;
    if (error != null) throw error;
  }
}
