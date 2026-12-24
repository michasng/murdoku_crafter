import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/play/index.dart';

void main() {
  group('resolveIronSwordHand', () {
    const murdererCell = CellPosition(column: 3, row: 3);

    test('given the victim is east, then it returns the right hand', () {
      expect(
        resolveIronSwordHand(
          murdererCell: murdererCell,
          victimCell: const CellPosition(column: 4, row: 2),
        ),
        IronSwordHand.right,
      );
    });

    test('given the victim is west, then it returns the left hand', () {
      expect(
        resolveIronSwordHand(
          murdererCell: murdererCell,
          victimCell: const CellPosition(column: 2, row: 2),
        ),
        IronSwordHand.left,
      );
    });
  });

  group('computeIronSwordAimTurns', () {
    const murdererCell = CellPosition(column: 3, row: 3);

    test('given the victim is east and above, then it aims from the right '
        'hand toward the victim', () {
      expect(
        computeIronSwordAimTurns(
          murdererCell: murdererCell,
          victimCell: const CellPosition(column: 4, row: 2),
        ),
        closeTo(0.1528, 0.0001),
      );
    });

    test('given the victim is east and below, then it aims from the right '
        'hand toward the victim', () {
      expect(
        computeIronSwordAimTurns(
          murdererCell: murdererCell,
          victimCell: const CellPosition(column: 4, row: 4),
        ),
        closeTo(0.4394, 0.0001),
      );
    });

    test('given the victim is west and above, then it aims from the left '
        'hand toward the victim', () {
      expect(
        computeIronSwordAimTurns(
          murdererCell: murdererCell,
          victimCell: const CellPosition(column: 2, row: 2),
        ),
        closeTo(-0.1528, 0.0001),
      );
    });

    test('given the victim is west and below, then it aims from the left '
        'hand toward the victim', () {
      expect(
        computeIronSwordAimTurns(
          murdererCell: murdererCell,
          victimCell: const CellPosition(column: 2, row: 4),
        ),
        closeTo(-0.4394, 0.0001),
      );
    });
  });

  group('ironSwordSwingTurns', () {
    group('given the right hand (victim east)', () {
      const aimTurns = 0.25;

      test(
        'given no progress, then the ironSword rests on the victim axis',
        () {
          expect(
            ironSwordSwingTurns(
              windupProgress: 0,
              sweepProgress: 0,
              aimTurns: aimTurns,
              hand: IronSwordHand.right,
            ),
            aimTurns,
          );
        },
      );

      test(
        'given a half-done windup, '
        'then the blade is rotated counter-clockwise above the victim axis',
        () {
          expect(
            ironSwordSwingTurns(
              windupProgress: 0.5,
              sweepProgress: 0,
              aimTurns: aimTurns,
              hand: IronSwordHand.right,
            ),
            lessThan(aimTurns),
          );
        },
      );

      test('given a done windup, '
          'then the blade peaks counter-clockwise above the victim axis', () {
        final peakTurns = ironSwordSwingTurns(
          windupProgress: 1,
          sweepProgress: 0,
          aimTurns: aimTurns,
          hand: IronSwordHand.right,
        );
        expect(peakTurns, aimTurns - ironSwordWindupBackTurns);
      });

      test('given a half-done sweep, '
          'then the blade swings clockwise toward the victim axis', () {
        final peakTurns = ironSwordSwingTurns(
          windupProgress: 1,
          sweepProgress: 0,
          aimTurns: aimTurns,
          hand: IronSwordHand.right,
        );
        final midSweepTurns = ironSwordSwingTurns(
          windupProgress: 1,
          sweepProgress: 0.5,
          aimTurns: aimTurns,
          hand: IronSwordHand.right,
        );
        expect(midSweepTurns, greaterThan(peakTurns));
        expect(midSweepTurns, lessThan(aimTurns));
      });

      test('given a done sweep, then the pose locks onto the victim axis', () {
        expect(
          ironSwordSwingTurns(
            windupProgress: 1,
            sweepProgress: 1,
            aimTurns: aimTurns,
            hand: IronSwordHand.right,
          ),
          aimTurns,
        );
      });
    });

    group('given the left hand (victim west)', () {
      const aimTurns = -0.25;

      test(
        'given no progress, then the ironSword rests on the victim axis',
        () {
          expect(
            ironSwordSwingTurns(
              windupProgress: 0,
              sweepProgress: 0,
              aimTurns: aimTurns,
              hand: IronSwordHand.left,
            ),
            aimTurns,
          );
        },
      );

      test('given a half-done windup, '
          'then the blade is rotated clockwise above the victim axis', () {
        expect(
          ironSwordSwingTurns(
            windupProgress: 0.5,
            sweepProgress: 0,
            aimTurns: aimTurns,
            hand: IronSwordHand.left,
          ),
          greaterThan(aimTurns),
        );
      });

      test('given a done windup, '
          'then the blade peaks clockwise above the victim axis', () {
        final peakTurns = ironSwordSwingTurns(
          windupProgress: 1,
          sweepProgress: 0,
          aimTurns: aimTurns,
          hand: IronSwordHand.left,
        );
        expect(peakTurns, aimTurns + ironSwordWindupBackTurns);
      });

      test('given a half-done sweep, '
          'then the blade swings counter-clockwise toward the victim axis', () {
        final peakTurns = ironSwordSwingTurns(
          windupProgress: 1,
          sweepProgress: 0,
          aimTurns: aimTurns,
          hand: IronSwordHand.left,
        );
        final midSweepTurns = ironSwordSwingTurns(
          windupProgress: 1,
          sweepProgress: 0.5,
          aimTurns: aimTurns,
          hand: IronSwordHand.left,
        );
        expect(midSweepTurns, lessThan(peakTurns));
        expect(midSweepTurns, greaterThan(aimTurns));
      });

      test('given a done sweep, then the pose locks onto the victim axis', () {
        expect(
          ironSwordSwingTurns(
            windupProgress: 1,
            sweepProgress: 1,
            aimTurns: aimTurns,
            hand: IronSwordHand.left,
          ),
          aimTurns,
        );
      });
    });
  });
}
