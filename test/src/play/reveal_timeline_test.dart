import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/play/index.dart';

void main() {
  group('RevealTimeline', () {
    test('given a correct submission, '
        'then the total duration spans all verdicts, the swing and the '
        'later of the fall and the screen splash fade', () {
      const timeline = RevealTimeline(
        verdictCount: 3,
        includesMurderScene: true,
      );
      final fallOrFade = victimFallDuration > screenSplashFadeDuration
          ? victimFallDuration
          : screenSplashFadeDuration;
      expect(
        timeline.totalDuration,
        verdictDuration * 3 +
            ironSwordWindupDuration +
            ironSwordSweepDuration +
            fallOrFade,
      );
    });

    test('given a wrong submission, '
        'then the total duration ends with the verdicts', () {
      const timeline = RevealTimeline(
        verdictCount: 3,
        includesMurderScene: false,
      );
      expect(timeline.totalDuration, const Duration(milliseconds: 1200));
    });

    test('given elapsed time inside a verdict\'s slot, '
        'then its progress is the linear fraction of that slot', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: true,
      );
      expect(
        timeline.verdictProgress(1, const Duration(milliseconds: 600)),
        0.5,
      );
    });

    test('given elapsed time between two verdicts, '
        'then the earlier verdict is done and the later one untouched', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: true,
      );
      final elapsed = verdictDuration;
      expect(timeline.verdictProgress(0, elapsed), 1);
      expect(timeline.verdictProgress(1, elapsed), 0);
    });

    test('given elapsed time past all verdicts, '
        'then every verdict is fully revealed', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: true,
      );
      final elapsed = verdictDuration * 2;
      expect(timeline.verdictProgress(0, elapsed), 1);
      expect(timeline.verdictProgress(1, elapsed), 1);
    });

    test('given a correct submission, '
        'then the ironSword winds up after the verdicts '
        'and the sweep ends at the impact moment', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: true,
      );
      final verdictsDone = verdictDuration * 2;
      expect(timeline.ironSwordWindupProgress(verdictsDone), 0);
      expect(
        timeline.ironSwordWindupProgress(
          verdictsDone + ironSwordWindupDuration ~/ 2,
        ),
        0.5,
      );
      expect(
        timeline.ironSwordWindupProgress(timeline.ironSwordImpactElapsed),
        1,
      );

      final sweepStart = verdictsDone + ironSwordWindupDuration;
      expect(timeline.ironSwordSweepProgress(sweepStart), 0);
      expect(
        timeline.ironSwordSweepProgress(
          sweepStart + ironSwordSweepDuration ~/ 2,
        ),
        0.5,
      );
      expect(
        timeline.ironSwordImpactElapsed,
        sweepStart + ironSwordSweepDuration,
      );
    });

    test('given a correct submission, '
        'then the impact is a distinct phase that begins when the sweep '
        'ends', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: true,
      );
      expect(
        timeline.ironSwordImpactProgress(
          timeline.ironSwordImpactElapsed - const Duration(milliseconds: 1),
        ),
        0,
      );
      expect(
        timeline.ironSwordImpactProgress(timeline.ironSwordImpactElapsed),
        1,
      );
      expect(timeline.ironSwordImpactProgress(timeline.totalDuration), 1);
    });

    test('given a wrong submission, '
        'then the ironSword never hits', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: false,
      );
      expect(timeline.ironSwordImpactProgress(const Duration(minutes: 1)), 0);
    });

    test('given a correct submission, '
        'then the fall starts at the impact moment '
        'and ends at the total duration', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: true,
      );
      expect(timeline.victimFallProgress(timeline.ironSwordImpactElapsed), 0);
      expect(
        timeline.victimFallProgress(
          timeline.ironSwordImpactElapsed + victimFallDuration ~/ 2,
        ),
        0.5,
      );
      expect(timeline.victimFallProgress(timeline.totalDuration), 1);
    });

    test('given a wrong submission, '
        'then the screen splash never covers the reveal', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: false,
      );
      final elapsed = const Duration(minutes: 1);
      expect(timeline.screenSplashOpacity(elapsed), 0);
      expect(timeline.screenSplashFadeProgress(elapsed), 0);
    });

    test('given a correct submission, '
        'then the screen splash covers the reveal from the impact '
        'and fades out while the victim falls', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: true,
      );
      expect(timeline.screenSplashOpacity(verdictDuration * 2), 0);
      expect(timeline.screenSplashOpacity(timeline.ironSwordImpactElapsed), 1);
      expect(
        timeline.screenSplashOpacity(
          timeline.ironSwordImpactElapsed + screenSplashFadeDuration ~/ 2,
        ),
        closeTo(0.5, 0.001),
      );
      expect(
        timeline.screenSplashOpacity(timeline.screenSplashFadeEndElapsed),
        0,
      );
    });

    test('given a correct submission, '
        'then the reveal ends after the screen splash has faded '
        'and the victim has fallen', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: true,
      );
      expect(
        timeline.screenSplashFadeEndElapsed,
        lessThanOrEqualTo(timeline.totalDuration),
      );
      expect(timeline.screenSplashOpacity(timeline.totalDuration), 0);
    });

    test('given a correct submission, '
        'then the total duration spans the later of the victim\'s fall '
        'and the screen splash fade', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: true,
      );
      final fallEnd = timeline.ironSwordImpactElapsed + victimFallDuration;
      final laterEnd = fallEnd > timeline.screenSplashFadeEndElapsed
          ? fallEnd
          : timeline.screenSplashFadeEndElapsed;
      expect(timeline.totalDuration, laterEnd);
    });

    test('given a wrong submission, '
        'then the ironSword never swings and the victim never falls', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: false,
      );
      final elapsed = const Duration(minutes: 1);
      expect(timeline.ironSwordWindupProgress(elapsed), 0);
      expect(timeline.ironSwordSweepProgress(elapsed), 0);
      expect(timeline.victimFallProgress(elapsed), 0);
    });
  });
}
