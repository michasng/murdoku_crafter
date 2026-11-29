/// How long each character's verdict takes to appear.
const verdictDuration = Duration(milliseconds: 400);

/// How long the victim takes to fall over in the reveal.
const victimFallDuration = Duration(milliseconds: 600);

/// Maps the reveal's elapsed time to the progress of each phase: the
/// verdicts appear one after another, and a correct submission ends with
/// the victim's fall.
final class RevealTimeline {
  /// Creates the timeline of a reveal with [verdictCount] verdicts that
  /// includes the victim's fall only when the submission is correct.
  const RevealTimeline({
    required this.verdictCount,
    required this.includesVictimFall,
  });

  /// How many verdicts appear, one after another.
  final int verdictCount;

  /// Whether the reveal ends with the victim's fall.
  final bool includesVictimFall;

  /// How long the whole reveal takes.
  Duration get totalDuration =>
      verdictDuration * verdictCount +
      (includesVictimFall ? victimFallDuration : Duration.zero);

  /// Returns the verdict's progress between 0 and 1 at [elapsed] reveal
  /// time; the verdict at [verdictIndex] starts once its predecessor is
  /// done.
  double verdictProgress(int verdictIndex, Duration elapsed) => _progressOf(
    elapsed,
    start: verdictDuration * verdictIndex,
    duration: verdictDuration,
  );

  /// Returns the victim's fall progress between 0 and 1 at [elapsed]
  /// reveal time; the fall starts once every verdict is done and is always
  /// 0 when the submission is wrong.
  double victimFallProgress(Duration elapsed) => includesVictimFall
      ? _progressOf(
          elapsed,
          start: verdictDuration * verdictCount,
          duration: victimFallDuration,
        )
      : 0.0;

  double _progressOf(
    Duration elapsed, {
    required Duration start,
    required Duration duration,
  }) => ((elapsed - start).inMicroseconds / duration.inMicroseconds).clamp(
    0.0,
    1.0,
  );
}
