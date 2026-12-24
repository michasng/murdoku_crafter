import '../domain/index.dart';
import 'assemble_batch_print_pages.dart';
import 'print_horizontal_margins.dart';
import 'run_batch_print.dart';

abstract interface class PuzzlePrinter {
  // Prints in the given order; also completes when the user cancels.
  Future<void> printPuzzles(
    List<Puzzle> puzzles, {
    required void Function(PrintProgress progress) onProgress,
    PrintHorizontalMargins horizontalMargins =
        PrintHorizontalMargins.defaultMargins,
  });

  // Prints in the given order; also completes when the user cancels.
  Future<void> printPages(
    List<PrintPage> pages, {
    required String documentName,
    required void Function(PrintProgress progress) onProgress,
  });
}
