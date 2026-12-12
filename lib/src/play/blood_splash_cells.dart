import 'dart:math';

import '../domain/index.dart';

/// How many cells beside the victim's cell the blood splashes reach.
const bloodSplashAdjacentCellCount = 3;

/// How many cells out from the victim's cell the splashed cells reach.
const bloodSplashAdjacentCellReach = 1;

/// Returns the cells the blood occupies when the ironSword hits: the cells
/// around [victimCell] — its own cell included — that carry an area and no
/// other object, picked from [puzzle] by [seed]. Occupies fewer cells when
/// fewer of them are valid.
Set<CellPosition> bloodSplashCells({
  required int seed,
  required Puzzle puzzle,
  required CellPosition victimCell,
}) {
  final splashedCells = <CellPosition>{
    if (_isVacant(puzzle, victimCell)) victimCell,
  };
  final adjacentCells = [
    for (
      var row = victimCell.row - bloodSplashAdjacentCellReach;
      row <= victimCell.row + bloodSplashAdjacentCellReach;
      row++
    )
      for (
        var column = victimCell.column - bloodSplashAdjacentCellReach;
        column <= victimCell.column + bloodSplashAdjacentCellReach;
        column++
      )
        if (column != victimCell.column || row != victimCell.row)
          CellPosition(column: column, row: row),
  ].where((position) => _isVacant(puzzle, position)).toList();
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

bool _isVacant(Puzzle puzzle, CellPosition position) {
  if (position.column < 0 ||
      position.column >= puzzle.columnCount ||
      position.row < 0 ||
      position.row >= puzzle.rowCount) {
    return false;
  }
  final cell = puzzle.cellAt(position);
  return cell.areaDefinitionId != null && cell.objectType == null;
}
