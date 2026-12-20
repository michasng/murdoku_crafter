import 'dart:async';

import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/print/index.dart';

class PuzzlePrinterSpy implements PuzzlePrinter {
  final printedBatches = <List<Puzzle>>[];

  PrintProgress? batchProgress;

  Completer<void>? dialog;

  Object? failure;

  @override
  Future<void> printPuzzles(
    List<Puzzle> puzzles, {
    required void Function(PrintProgress progress) onProgress,
  }) async {
    printedBatches.add(puzzles);
    final progress = batchProgress;
    if (progress != null) onProgress(progress);
    await dialog?.future;
    final error = failure;
    if (error != null) throw error;
  }
}
