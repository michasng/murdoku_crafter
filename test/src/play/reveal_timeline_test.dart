import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/play/index.dart';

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
            knifeWindupDuration +
            knifeSweepDuration +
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
        'then the knife winds up after the verdicts '
        'and the sweep ends at the impact moment', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: true,
      );
      final verdictsDone = verdictDuration * 2;
      expect(timeline.knifeWindupProgress(verdictsDone), 0);
      expect(
        timeline.knifeWindupProgress(verdictsDone + knifeWindupDuration ~/ 2),
        0.5,
      );
      expect(timeline.knifeWindupProgress(timeline.knifeImpactElapsed), 1);

      final sweepStart = verdictsDone + knifeWindupDuration;
      expect(timeline.knifeSweepProgress(sweepStart), 0);
      expect(
        timeline.knifeSweepProgress(sweepStart + knifeSweepDuration ~/ 2),
        0.5,
      );
      expect(timeline.knifeImpactElapsed, sweepStart + knifeSweepDuration);
    });

    test('given a correct submission, '
        'then the impact is a distinct phase that begins when the sweep '
        'ends', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: true,
      );
      expect(
        timeline.knifeImpactProgress(
          timeline.knifeImpactElapsed - const Duration(milliseconds: 1),
        ),
        0,
      );
      expect(timeline.knifeImpactProgress(timeline.knifeImpactElapsed), 1);
      expect(timeline.knifeImpactProgress(timeline.totalDuration), 1);
    });

    test('given a wrong submission, '
        'then the knife never hits', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: false,
      );
      expect(timeline.knifeImpactProgress(const Duration(minutes: 1)), 0);
    });

    test('given a correct submission, '
        'then the fall starts at the impact moment '
        'and ends at the total duration', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: true,
      );
      expect(timeline.victimFallProgress(timeline.knifeImpactElapsed), 0);
      expect(
        timeline.victimFallProgress(
          timeline.knifeImpactElapsed + victimFallDuration ~/ 2,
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
      expect(timeline.screenSplashOpacity(timeline.knifeImpactElapsed), 1);
      expect(
        timeline.screenSplashOpacity(
          timeline.knifeImpactElapsed + screenSplashFadeDuration ~/ 2,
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
      final fallEnd = timeline.knifeImpactElapsed + victimFallDuration;
      final laterEnd = fallEnd > timeline.screenSplashFadeEndElapsed
          ? fallEnd
          : timeline.screenSplashFadeEndElapsed;
      expect(timeline.totalDuration, laterEnd);
    });

    test('given a wrong submission, '
        'then the knife never swings and the victim never falls', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesMurderScene: false,
      );
      final elapsed = const Duration(minutes: 1);
      expect(timeline.knifeWindupProgress(elapsed), 0);
      expect(timeline.knifeSweepProgress(elapsed), 0);
      expect(timeline.victimFallProgress(elapsed), 0);
    });
  });
}
