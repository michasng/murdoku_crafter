import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../theme/index.dart';
import 'puzzle_sheet.dart';
import 'sketch_map_sheet.dart';
import 'solution_sheet.dart';

// A null colorScheme prints in the global color scheme.
typedef PrintPage = ({Widget sheet, AppColorScheme? colorScheme});

List<PrintPage> assembleBatchPrintPages(List<Puzzle> puzzles) {
  final entries = [
    for (final (index, puzzle) in puzzles.indexed)
      (ordinal: index + 1, puzzle: puzzle),
  ];
  final solutionChunks = _chunked(entries, SolutionSheet.maximumEntryCount);
  final sketchChunks = _chunked(entries, SketchMapSheet.maximumEntryCount);
  return [
    for (final entry in entries)
      (
        sheet: PuzzleSheet(puzzle: entry.puzzle, ordinal: entry.ordinal),
        colorScheme: entry.puzzle.colorScheme,
      ),
    for (final (index, chunk) in solutionChunks.indexed)
      (
        sheet: SolutionSheet(entries: chunk, first: index == 0),
        colorScheme: null,
      ),
    for (final chunk in sketchChunks)
      (sheet: SketchMapSheet(entries: chunk), colorScheme: null),
  ];
}

List<List<T>> _chunked<T>(List<T> items, int size) => [
  for (var start = 0; start < items.length; start += size)
    items.sublist(start, (start + size).clamp(0, items.length)),
];
