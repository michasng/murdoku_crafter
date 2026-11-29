/// How long each character's verdict takes to appear.
const verdictDuration = Duration(milliseconds: 400);

/// How long the victim takes to fall over in the reveal.
const victimFallDuration = Duration(milliseconds: 600);

/// How long the murderer takes to wind the knife up in the reveal.
const knifeWindupDuration = Duration(milliseconds: 500);

/// How long the knife takes to sweep onto the victim in the reveal.
const knifeSweepDuration = Duration(milliseconds: 200);

/// How long the blood splashes over the screen take to fade out after
/// the knife hits.
const screenSplashFadeDuration = Duration(milliseconds: 1000);

/// Maps the reveal's elapsed time to the progress of each phase: the
/// verdicts appear one after another, then a correct submission swings
/// the knife — windup, then sweep — and ends with the victim's fall
/// under blood splashes that briefly cover the screen and fade out.
final class RevealTimeline {
  /// Creates the timeline of a reveal with [verdictCount] verdicts that
  /// includes the knife swing and the victim's fall only when the
  /// submission is correct.
  const RevealTimeline({
    required this.verdictCount,
    required this.includesMurderScene,
  });

  /// How many verdicts appear, one after another.
  final int verdictCount;

  /// Whether the reveal continues with the knife swing and the victim's
  /// fall after the verdicts.
  final bool includesMurderScene;

  /// The elapsed reveal time at which the knife starts winding up.
  Duration get knifeSwingStartElapsed => verdictDuration * verdictCount;

  /// The elapsed reveal time at which the sweep ends and the knife hits.
  Duration get knifeImpactElapsed =>
      knifeSwingStartElapsed + knifeWindupDuration + knifeSweepDuration;

  /// The elapsed reveal time at which the screen splashes are gone.
  Duration get screenSplashFadeEndElapsed =>
      knifeImpactElapsed + screenSplashFadeDuration;

  /// How long the whole reveal takes; the victim's fall and the screen
  /// splash fade both start at the impact, so the reveal is over once
  /// the later of the two is done.
  Duration get totalDuration => includesMurderScene
      ? knifeImpactElapsed + _murderSceneDurationAfterImpact
      : knifeSwingStartElapsed;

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

  /// Returns the knife's windup progress between 0 and 1 at [elapsed]
  /// reveal time; the windup starts once every verdict is done and is
  /// always 0 when the submission is wrong.
  double knifeWindupProgress(Duration elapsed) => includesMurderScene
      ? _progressOf(
          elapsed,
          start: knifeSwingStartElapsed,
          duration: knifeWindupDuration,
        )
      : 0.0;

  /// Returns the knife's sweep progress between 0 and 1 at [elapsed]
  /// reveal time; the sweep starts once the windup is done and is always
  /// 0 when the submission is wrong.
  double knifeSweepProgress(Duration elapsed) => includesMurderScene
      ? _progressOf(
          elapsed,
          start: knifeSwingStartElapsed + knifeWindupDuration,
          duration: knifeSweepDuration,
        )
      : 0.0;

  /// Returns the impact's progress between 0 and 1 at [elapsed] reveal
  /// time: the impact is the distinct phase that begins when the sweep
  /// ends, so the progress jumps from 0 to 1 at that moment and stays
  /// there; it is always 0 when the submission is wrong.
  double knifeImpactProgress(Duration elapsed) =>
      includesMurderScene && elapsed >= knifeImpactElapsed ? 1 : 0;

  /// Returns the victim's fall progress between 0 and 1 at [elapsed]
  /// reveal time; the fall starts once the knife hits and is always 0
  /// when the submission is wrong.
  double victimFallProgress(Duration elapsed) => includesMurderScene
      ? _progressOf(
          elapsed,
          start: knifeImpactElapsed,
          duration: victimFallDuration,
        )
      : 0.0;

  /// Returns the screen splash's fade progress between 0 and 1 at
  /// [elapsed] reveal time; the fade starts once the knife hits and is
  /// always 0 when the submission is wrong.
  double screenSplashFadeProgress(Duration elapsed) => includesMurderScene
      ? _progressOf(
          elapsed,
          start: knifeImpactElapsed,
          duration: screenSplashFadeDuration,
        )
      : 0.0;

  /// Returns how opaque the screen splashes are between 0 and 1 at
  /// [elapsed] reveal time: they cover the reveal from the impact on
  /// and fade out while the victim falls.
  double screenSplashOpacity(Duration elapsed) {
    if (knifeImpactProgress(elapsed) == 0) return 0;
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
