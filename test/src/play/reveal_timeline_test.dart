import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/play/index.dart';

void main() {
  group('RevealTimeline', () {
    test('given a correct submission, '
        'then the total duration spans all verdicts plus the fall', () {
      const timeline = RevealTimeline(
        verdictCount: 3,
        includesVictimFall: true,
      );
      expect(timeline.totalDuration, const Duration(milliseconds: 1800));
    });

    test('given a wrong submission, '
        'then the total duration ends with the verdicts', () {
      const timeline = RevealTimeline(
        verdictCount: 3,
        includesVictimFall: false,
      );
      expect(timeline.totalDuration, const Duration(milliseconds: 1200));
    });

    test('given elapsed time inside a verdict\'s slot, '
        'then its progress is the linear fraction of that slot', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesVictimFall: true,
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
        includesVictimFall: true,
      );
      final elapsed = verdictDuration;
      expect(timeline.verdictProgress(0, elapsed), 1);
      expect(timeline.verdictProgress(1, elapsed), 0);
    });

    test('given elapsed time past all verdicts, '
        'then every verdict is fully revealed', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesVictimFall: true,
      );
      final elapsed = verdictDuration * 2;
      expect(timeline.verdictProgress(0, elapsed), 1);
      expect(timeline.verdictProgress(1, elapsed), 1);
    });

    test(
      'given a correct submission, '
      'then the fall starts after the verdicts and ends at the total duration',
      () {
        const timeline = RevealTimeline(
          verdictCount: 2,
          includesVictimFall: true,
        );
        expect(timeline.victimFallProgress(verdictDuration * 2), 0);
        expect(
          timeline.victimFallProgress(
            verdictDuration * 2 + victimFallDuration ~/ 2,
          ),
          0.5,
        );
        expect(timeline.victimFallProgress(timeline.totalDuration), 1);
      },
    );

    test('given a wrong submission, '
        'then the victim never falls', () {
      const timeline = RevealTimeline(
        verdictCount: 2,
        includesVictimFall: false,
      );
      expect(timeline.victimFallProgress(const Duration(minutes: 1)), 0);
    });
  });
}
