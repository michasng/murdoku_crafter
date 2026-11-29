import 'dart:math';

import '../domain/index.dart';

/// How many cells beside the victim's cell the blood splashes reach.
const bloodSplashAdjacentCellCount = 3;

/// How many cells out from the victim's cell the splashed cells reach.
const bloodSplashAdjacentCellReach = 1;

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
      var row = max(0, victimCell.row - bloodSplashAdjacentCellReach);
      row <= min(rowCount - 1, victimCell.row + bloodSplashAdjacentCellReach);
      row++
    )
      for (
        var column = max(0, victimCell.column - bloodSplashAdjacentCellReach);
        column <=
            min(
              columnCount - 1,
              victimCell.column + bloodSplashAdjacentCellReach,
            );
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
