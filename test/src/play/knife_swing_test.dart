import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/play/index.dart';

void main() {
  group('knifeSwingTurns', () {
    const aimTurns = -0.125;

    test('given no progress, then the knife rests on the victim axis', () {
      expect(
        knifeSwingTurns(
          windupProgress: 0,
          sweepProgress: 0,
          aimTurns: aimTurns,
        ),
        aimTurns,
      );
    });

    test('given a half-done windup, '
        'then the blade is rotated back from the victim axis', () {
      expect(
        knifeSwingTurns(
          windupProgress: 0.5,
          sweepProgress: 0,
          aimTurns: aimTurns,
        ),
        lessThan(aimTurns),
      );
    });

    test('given a done windup, '
        'then the blade peaks at its farthest turn from the victim axis', () {
      final peakTurns = knifeSwingTurns(
        windupProgress: 1,
        sweepProgress: 0,
        aimTurns: aimTurns,
      );
      expect(peakTurns, aimTurns - knifeWindupBackTurns);
    });

    test('given a half-done sweep, '
        'then the blade is closer to the victim axis than at its peak', () {
      final peakTurns = knifeSwingTurns(
        windupProgress: 1,
        sweepProgress: 0,
        aimTurns: aimTurns,
      );
      final midSweepTurns = knifeSwingTurns(
        windupProgress: 1,
        sweepProgress: 0.5,
        aimTurns: aimTurns,
      );
      expect(midSweepTurns, greaterThan(peakTurns));
      expect(midSweepTurns, lessThan(aimTurns));
    });

    test('given a done sweep, then the pose locks onto the victim axis', () {
      expect(
        knifeSwingTurns(
          windupProgress: 1,
          sweepProgress: 1,
          aimTurns: aimTurns,
        ),
        aimTurns,
      );
    });

    test('given a fully eased swing, '
        'then the windup peaks before the sweep brings the blade back', () {
      var farthestFromAim = 0.0;
      var turnsAtFarthest = aimTurns;
      for (var step = 0; step <= 10; step++) {
        final windupProgress = (step / 5).clamp(0.0, 1.0);
        final sweepProgress = ((step - 5) / 5).clamp(0.0, 1.0);
        final turns = knifeSwingTurns(
          windupProgress: windupProgress,
          sweepProgress: sweepProgress,
          aimTurns: aimTurns,
        );
        final distanceFromAim = (turns - aimTurns).abs();
        if (distanceFromAim > farthestFromAim) {
          farthestFromAim = distanceFromAim;
          turnsAtFarthest = turns;
        }
      }
      expect(turnsAtFarthest, aimTurns - knifeWindupBackTurns);
    });
  });
}
