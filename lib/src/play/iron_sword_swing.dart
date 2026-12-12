/// How far the blade winds up away from the victim axis, in fractional
/// turns.
const ironSwordWindupBackTurns = 0.25;

/// Returns the ironSword's rotation in fractional clockwise turns during the
/// murder swing: the first [ironSwordWindupProgress] share of the swing eases
/// the blade back from the victim axis [aimTurns], then the
/// [ironSwordSweepProgress] share strikes it back onto the axis, where it
/// stays.
double ironSwordSwingTurns({
  required double windupProgress,
  required double sweepProgress,
  required double aimTurns,
}) =>
    aimTurns -
    ironSwordWindupBackTurns *
        (_easeOutCubic(windupProgress) - _easeInCubic(sweepProgress));

double _easeOutCubic(double progress) {
  final remaining = 1 - progress;
  return 1 - remaining * remaining * remaining;
}

double _easeInCubic(double progress) => progress * progress * progress;
