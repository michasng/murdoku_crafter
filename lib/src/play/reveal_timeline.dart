const verdictDuration = Duration(milliseconds: 400);

const victimFallDuration = Duration(milliseconds: 600);

const ironSwordWindupDuration = Duration(milliseconds: 500);

const ironSwordSweepDuration = Duration(milliseconds: 200);

const screenSplashFadeDuration = Duration(milliseconds: 1000);

final class RevealTimeline {
  const RevealTimeline({
    required this.verdictCount,
    required this.includesMurderScene,
  });

  final int verdictCount;

  final bool includesMurderScene;

  Duration get ironSwordSwingStartElapsed => verdictDuration * verdictCount;

  Duration get ironSwordImpactElapsed =>
      ironSwordSwingStartElapsed +
      ironSwordWindupDuration +
      ironSwordSweepDuration;

  Duration get screenSplashFadeEndElapsed =>
      ironSwordImpactElapsed + screenSplashFadeDuration;

  // The victim's fall and the splash fade both start at impact, so the reveal
  // ends when the longer of the two is done.
  Duration get totalDuration => includesMurderScene
      ? ironSwordImpactElapsed + _murderSceneDurationAfterImpact
      : ironSwordSwingStartElapsed;

  Duration get _murderSceneDurationAfterImpact =>
      victimFallDuration > screenSplashFadeDuration
      ? victimFallDuration
      : screenSplashFadeDuration;

  double verdictProgress(int verdictIndex, Duration elapsed) => _progressOf(
    elapsed,
    start: verdictDuration * verdictIndex,
    duration: verdictDuration,
  );

  double ironSwordWindupProgress(Duration elapsed) => includesMurderScene
      ? _progressOf(
          elapsed,
          start: ironSwordSwingStartElapsed,
          duration: ironSwordWindupDuration,
        )
      : 0.0;

  double ironSwordSweepProgress(Duration elapsed) => includesMurderScene
      ? _progressOf(
          elapsed,
          start: ironSwordSwingStartElapsed + ironSwordWindupDuration,
          duration: ironSwordSweepDuration,
        )
      : 0.0;

  // The impact is a one-shot event rather than an animated phase, so it
  // switches on instead of ramping.
  double ironSwordImpactProgress(Duration elapsed) =>
      includesMurderScene && elapsed >= ironSwordImpactElapsed ? 1 : 0;

  double victimFallProgress(Duration elapsed) => includesMurderScene
      ? _progressOf(
          elapsed,
          start: ironSwordImpactElapsed,
          duration: victimFallDuration,
        )
      : 0.0;

  double screenSplashFadeProgress(Duration elapsed) => includesMurderScene
      ? _progressOf(
          elapsed,
          start: ironSwordImpactElapsed,
          duration: screenSplashFadeDuration,
        )
      : 0.0;

  double screenSplashOpacity(Duration elapsed) {
    if (ironSwordImpactProgress(elapsed) == 0) return 0;
    return 1 - screenSplashFadeProgress(elapsed);
  }

  double _progressOf(
    Duration elapsed, {
    required Duration start,
    required Duration duration,
  }) => ((elapsed - start).inMicroseconds / duration.inMicroseconds).clamp(
    0.0,
    1.0,
  );
}
