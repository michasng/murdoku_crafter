/// How long each character's verdict takes to appear.
const verdictDuration = Duration(milliseconds: 400);

/// How long the victim takes to fall over in the reveal.
const victimFallDuration = Duration(milliseconds: 600);

/// How long the murderer takes to wind the ironSword up in the reveal.
const ironSwordWindupDuration = Duration(milliseconds: 500);

/// How long the ironSword takes to sweep onto the victim in the reveal.
const ironSwordSweepDuration = Duration(milliseconds: 200);

/// How long the blood splashes over the screen take to fade out after
/// the ironSword hits.
const screenSplashFadeDuration = Duration(milliseconds: 1000);

/// Maps the reveal's elapsed time to the progress of each phase: the
/// verdicts appear one after another, then a correct submission swings
/// the ironSword — windup, then sweep — and ends with the victim's fall
/// under blood splashes that briefly cover the screen and fade out.
final class RevealTimeline {
  /// Creates the timeline of a reveal with [verdictCount] verdicts that
  /// includes the ironSword swing and the victim's fall only when the
  /// submission is correct.
  const RevealTimeline({
    required this.verdictCount,
    required this.includesMurderScene,
  });

  /// How many verdicts appear, one after another.
  final int verdictCount;

  /// Whether the reveal continues with the ironSword swing and the victim's
  /// fall after the verdicts.
  final bool includesMurderScene;

  /// The elapsed reveal time at which the ironSword starts winding up.
  Duration get ironSwordSwingStartElapsed => verdictDuration * verdictCount;

  /// The elapsed reveal time at which the sweep ends and the ironSword hits.
  Duration get ironSwordImpactElapsed =>
      ironSwordSwingStartElapsed +
      ironSwordWindupDuration +
      ironSwordSweepDuration;

  /// The elapsed reveal time at which the screen splashes are gone.
  Duration get screenSplashFadeEndElapsed =>
      ironSwordImpactElapsed + screenSplashFadeDuration;

  /// How long the whole reveal takes; the victim's fall and the screen
  /// splash fade both start at the impact, so the reveal is over once
  /// the later of the two is done.
  Duration get totalDuration => includesMurderScene
      ? ironSwordImpactElapsed + _murderSceneDurationAfterImpact
      : ironSwordSwingStartElapsed;

  /// How long the murder scene runs after the impact: until the victim's
  /// fall and the screen splash fade are both done, whichever ends later.
  Duration get _murderSceneDurationAfterImpact =>
      victimFallDuration > screenSplashFadeDuration
      ? victimFallDuration
      : screenSplashFadeDuration;

  /// Returns the verdict's progress between 0 and 1 at [elapsed] reveal
  /// time; the verdict at [verdictIndex] starts once its predecessor is
  /// done.
  double verdictProgress(int verdictIndex, Duration elapsed) => _progressOf(
    elapsed,
    start: verdictDuration * verdictIndex,
    duration: verdictDuration,
  );

  /// Returns the ironSword's windup progress between 0 and 1 at [elapsed]
  /// reveal time; the windup starts once every verdict is done and is
  /// always 0 when the submission is wrong.
  double ironSwordWindupProgress(Duration elapsed) => includesMurderScene
      ? _progressOf(
          elapsed,
          start: ironSwordSwingStartElapsed,
          duration: ironSwordWindupDuration,
        )
      : 0.0;

  /// Returns the ironSword's sweep progress between 0 and 1 at [elapsed]
  /// reveal time; the sweep starts once the windup is done and is always
  /// 0 when the submission is wrong.
  double ironSwordSweepProgress(Duration elapsed) => includesMurderScene
      ? _progressOf(
          elapsed,
          start: ironSwordSwingStartElapsed + ironSwordWindupDuration,
          duration: ironSwordSweepDuration,
        )
      : 0.0;

  /// Returns the impact's progress between 0 and 1 at [elapsed] reveal
  /// time: the impact is the distinct phase that begins when the sweep
  /// ends, so the progress jumps from 0 to 1 at that moment and stays
  /// there; it is always 0 when the submission is wrong.
  double ironSwordImpactProgress(Duration elapsed) =>
      includesMurderScene && elapsed >= ironSwordImpactElapsed ? 1 : 0;

  /// Returns the victim's fall progress between 0 and 1 at [elapsed]
  /// reveal time; the fall starts once the ironSword hits and is always 0
  /// when the submission is wrong.
  double victimFallProgress(Duration elapsed) => includesMurderScene
      ? _progressOf(
          elapsed,
          start: ironSwordImpactElapsed,
          duration: victimFallDuration,
        )
      : 0.0;

  /// Returns the screen splash's fade progress between 0 and 1 at
  /// [elapsed] reveal time; the fade starts once the ironSword hits and is
  /// always 0 when the submission is wrong.
  double screenSplashFadeProgress(Duration elapsed) => includesMurderScene
      ? _progressOf(
          elapsed,
          start: ironSwordImpactElapsed,
          duration: screenSplashFadeDuration,
        )
      : 0.0;

  /// Returns how opaque the screen splashes are between 0 and 1 at
  /// [elapsed] reveal time: they cover the reveal from the impact on
  /// and fade out while the victim falls.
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
