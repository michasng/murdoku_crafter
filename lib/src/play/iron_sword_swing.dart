const ironSwordWindupBackTurns = 0.25;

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
