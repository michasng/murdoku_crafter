import 'dart:math' as math;

import '../domain/index.dart';
import '../map/index.dart';

const ironSwordWindupBackTurns = 0.25;

const _cellCenterFraction = 0.5;

IronSwordHand resolveIronSwordHand({
  required CellPosition murdererCell,
  required CellPosition victimCell,
}) => victimCell.column < murdererCell.column
    ? IronSwordHand.left
    : IronSwordHand.right;

// Measured from upright because the sword artwork is rotated upright before swinging.
double computeIronSwordAimTurns({
  required CellPosition murdererCell,
  required CellPosition victimCell,
  IronSwordHand? hand,
}) {
  final resolvedHand =
      hand ??
      resolveIronSwordHand(murdererCell: murdererCell, victimCell: victimCell);
  final deltaX =
      (victimCell.column + _cellCenterFraction) -
      (murdererCell.column + resolvedHand.cellXFraction);
  final deltaY =
      (victimCell.row + _cellCenterFraction) -
      (murdererCell.row + resolvedHand.cellYFraction);
  return math.atan2(deltaX, -deltaY) / (2 * math.pi);
}

double ironSwordSwingTurns({
  required double windupProgress,
  required double sweepProgress,
  required double aimTurns,
  required IronSwordHand hand,
}) {
  final windupSign = switch (hand) {
    IronSwordHand.right => -1,
    IronSwordHand.left => 1,
  };
  return aimTurns +
      windupSign *
          ironSwordWindupBackTurns *
          (_easeOutCubic(windupProgress) - _easeInCubic(sweepProgress));
}

double _easeOutCubic(double progress) {
  final remaining = 1 - progress;
  return 1 - remaining * remaining * remaining;
}

double _easeInCubic(double progress) => progress * progress * progress;
