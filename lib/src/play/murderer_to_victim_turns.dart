import 'dart:math' as math;

import '../domain/index.dart';

// Measured from upright because the sword artwork is drawn pointing up.
double murdererToVictimTurns({
  required CellPosition murdererCell,
  required CellPosition victimCell,
}) =>
    math.atan2(
      victimCell.column - murdererCell.column,
      murdererCell.row - victimCell.row,
    ) /
    (2 * math.pi);
