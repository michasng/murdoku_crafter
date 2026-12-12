import 'dart:math' as math;

import '../domain/index.dart';

/// Returns the murderer-to-victim direction as fractional turns clockwise
/// from pointing up: the rotation that aims an iron sword drawn pointing up at
/// the victim.
double murdererToVictimTurns({
  required CellPosition murdererCell,
  required CellPosition victimCell,
}) =>
    math.atan2(
      victimCell.column - murdererCell.column,
      murdererCell.row - victimCell.row,
    ) /
    (2 * math.pi);
