import 'dart:math';

import '../domain/index.dart';

/// How many cells beside the victim's cell the blood splashes reach.
const bloodSplashAdjacentCellCount = 3;

/// Returns the cells the blood splashes across when the knife hits: the
/// [victimCell] plus a few cells beside it, picked from the cells inside
/// the [columnCount] × [rowCount] map by [seed].
Set<CellPosition> bloodSplashCells({
  required int seed,
  required CellPosition victimCell,
  required int columnCount,
  required int rowCount,
}) {
  final adjacentCells = [
    for (
      var row = max(0, victimCell.row - 1);
      row <= min(rowCount - 1, victimCell.row + 1);
      row++
    )
      for (
        var column = max(0, victimCell.column - 1);
        column <= min(columnCount - 1, victimCell.column + 1);
        column++
      )
        if (column != victimCell.column || row != victimCell.row)
          CellPosition(column: column, row: row),
  ];
  final splashedCells = {victimCell};
  final random = Random(seed);
  for (
    var count = 0;
    count < bloodSplashAdjacentCellCount && adjacentCells.isNotEmpty;
    count++
  ) {
    splashedCells.add(
      adjacentCells.removeAt(random.nextInt(adjacentCells.length)),
    );
  }
  return splashedCells;
}
