import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../theme/index.dart';
import 'print_horizontal_margins.dart';
import 'puzzle_sheet.dart';
import 'sketch_grid_sheet.dart';
import 'solution_sheet.dart';

// A null colorScheme prints in the global color scheme.
typedef PrintPage = ({
  Widget sheet,
  AppColorScheme? colorScheme,
  bool adjustableMargins,
});

List<PrintPage> assembleBatchPrintPages(
  List<Puzzle> puzzles, {
  PrintHorizontalMargins horizontalMargins =
      PrintHorizontalMargins.defaultMargins,
}) {
  final entries = [
    for (final (index, puzzle) in puzzles.indexed)
      (ordinal: index + 1, puzzle: puzzle),
  ];
  final solutionChunks = _chunked(entries, SolutionSheet.maximumEntryCount);
  final sketchChunks = _chunked(entries, SketchGridSheet.maximumEntryCount);
  return [
    for (final entry in entries)
      (
        sheet: PuzzleSheet(
          puzzle: entry.puzzle,
          ordinal: entry.ordinal,
          horizontalMargins: horizontalMargins,
        ),
        colorScheme: entry.puzzle.colorScheme,
        adjustableMargins: true,
      ),
    for (final (index, chunk) in solutionChunks.indexed)
      (
        sheet: SolutionSheet(
          entries: chunk,
          first: index == 0,
          horizontalMargins: horizontalMargins,
        ),
        colorScheme: null,
        adjustableMargins: true,
      ),
    for (final chunk in sketchChunks)
      (
        sheet: SketchGridSheet(entries: chunk),
        colorScheme: null,
        adjustableMargins: false,
      ),
  ];
}

List<List<T>> _chunked<T>(List<T> items, int size) => [
  for (var start = 0; start < items.length; start += size)
    items.sublist(start, (start + size).clamp(0, items.length)),
];
