import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../theme/index.dart';
import 'puzzle_sheet.dart';
import 'sketch_map_sheet.dart';
import 'solution_sheet.dart';

const _entriesPerSheet = 2;

// A null palette prints in the global color scheme.
typedef PrintPage = ({Widget sheet, AppPalette? palette});

List<PrintPage> assembleBatchPrintPages(List<Puzzle> puzzles) {
  final entries = [
    for (final (index, puzzle) in puzzles.indexed)
      (ordinal: index + 1, puzzle: puzzle),
  ];
  final chunks = [
    for (var start = 0; start < entries.length; start += _entriesPerSheet)
      entries.sublist(
        start,
        (start + _entriesPerSheet).clamp(0, entries.length),
      ),
  ];
  return [
    for (final entry in entries)
      (
        sheet: PuzzleSheet(puzzle: entry.puzzle, ordinal: entry.ordinal),
        palette: entry.puzzle.palette,
      ),
    for (final (index, chunk) in chunks.indexed)
      (sheet: SolutionSheet(entries: chunk, first: index == 0), palette: null),
    for (final chunk in chunks)
      (sheet: SketchMapSheet(entries: chunk), palette: null),
  ];
}
