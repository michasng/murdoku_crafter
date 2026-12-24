import 'dart:async';

import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/print/index.dart';

class PuzzlePrinterSpy implements PuzzlePrinter {
  final printedBatches = <List<Puzzle>>[];

  final printedHorizontalMargins = <PrintHorizontalMargins>[];

  final printedPages = <List<PrintPage>>[];

  final printedDocumentNames = <String>[];

  PrintProgress? batchProgress;

  Completer<void>? dialog;

  Object? failure;

  @override
  Future<void> printPuzzles(
    List<Puzzle> puzzles, {
    required void Function(PrintProgress progress) onProgress,
    PrintHorizontalMargins horizontalMargins =
        PrintHorizontalMargins.defaultMargins,
  }) async {
    printedBatches.add(puzzles);
    printedHorizontalMargins.add(horizontalMargins);
    await _finishPrint(onProgress);
  }

  @override
  Future<void> printPages(
    List<PrintPage> pages, {
    required String documentName,
    required void Function(PrintProgress progress) onProgress,
  }) async {
    printedPages.add(pages);
    printedDocumentNames.add(documentName);
    await _finishPrint(onProgress);
  }

  Future<void> _finishPrint(
    void Function(PrintProgress progress) onProgress,
  ) async {
    final progress = batchProgress;
    if (progress != null) onProgress(progress);
    await dialog?.future;
    final error = failure;
    if (error != null) throw error;
  }
}
