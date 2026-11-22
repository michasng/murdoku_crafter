import 'cell_position.dart';
import 'puzzle.dart';

/// The cells of [puzzle]'s map that share a row or column with one of
/// [placedCells], without the placed cells themselves.
Set<CellPosition> findBlockedCells(
  Puzzle puzzle,
  Set<CellPosition> placedCells,
) => {
  for (var row = 0; row < puzzle.rowCount; row++)
    for (var column = 0; column < puzzle.columnCount; column++)
      if (CellPosition(column: column, row: row) case final position
          when !puzzle.cellAt(position).isEmpty &&
              !placedCells.contains(position) &&
              placedCells.any(
                (placed) =>
                    placed.row == position.row ||
                    placed.column == position.column,
              ))
        position,
};
