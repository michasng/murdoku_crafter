import 'cell_position.dart';
import 'puzzle.dart';

/// The cells of [puzzle]'s map that share a row or column with one of
/// [placedCells], without the placed cells themselves.
Set<CellPosition> findBlockedCells(
  Puzzle puzzle,
  Set<CellPosition> placedCells,
) => {
  for (final position in puzzle.positions)
    if (!puzzle.cellAt(position).isEmpty &&
        !placedCells.contains(position) &&
        placedCells.any(
          (placed) =>
              placed.row == position.row || placed.column == position.column,
        ))
      position,
};
