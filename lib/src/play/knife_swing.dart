/// How far the blade winds up away from the victim axis, in fractional
/// turns.
const knifeWindupBackTurns = 0.25;

/// Returns the knife's rotation in fractional clockwise turns during the
/// murder swing: the first [knifeWindupProgress] share of the swing eases
/// the blade back from the victim axis [aimTurns], then the
/// [knifeSweepProgress] share strikes it back onto the axis, where it
/// stays.
double knifeSwingTurns({
  required double windupProgress,
  required double sweepProgress,
  required double aimTurns,
}) =>
    aimTurns -
    knifeWindupBackTurns *
        (_easeOutCubic(windupProgress) - _easeInCubic(sweepProgress));

double _easeOutCubic(double progress) {
  final remaining = 1 - progress;
  return 1 - remaining * remaining * remaining;
}

double _easeInCubic(double progress) => progress * progress * progress;
