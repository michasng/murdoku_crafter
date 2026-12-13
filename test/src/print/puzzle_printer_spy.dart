import 'dart:async';

import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/print/index.dart';

class PuzzlePrinterSpy implements PuzzlePrinter {
  final printedPuzzles = <Puzzle>[];

  Completer<void>? dialog;

  Object? failure;

  @override
  Future<void> printPuzzle(Puzzle puzzle) async {
    printedPuzzles.add(puzzle);
    await dialog?.future;
    final error = failure;
    if (error != null) throw error;
  }
}
