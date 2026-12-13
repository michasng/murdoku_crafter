import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/play/index.dart';

void main() {
  group('murdererToVictimTurns', () {
    const murdererCell = CellPosition(column: 3, row: 3);

    double turnsTowards(CellPosition victimCell) => murdererToVictimTurns(
      murdererCell: murdererCell,
      victimCell: victimCell,
    );

    test('given the victim is above, then the direction is up', () {
      expect(turnsTowards(const CellPosition(column: 3, row: 2)), 0);
    });

    test('given the victim is above and to the right, then the direction is '
        'up-right', () {
      expect(
        turnsTowards(const CellPosition(column: 4, row: 2)),
        closeTo(0.125, 0.0001),
      );
    });

    test('given the victim is to the right, then the direction is right', () {
      expect(
        turnsTowards(const CellPosition(column: 4, row: 3)),
        closeTo(0.25, 0.0001),
      );
    });

    test('given the victim is below and to the right, then the direction is '
        'down-right', () {
      expect(
        turnsTowards(const CellPosition(column: 4, row: 4)),
        closeTo(0.375, 0.0001),
      );
    });

    test('given the victim is below, then the direction is down', () {
      expect(
        turnsTowards(const CellPosition(column: 3, row: 4)),
        closeTo(0.5, 0.0001),
      );
    });

    test('given the victim is below and to the left, then the direction is '
        'down-left', () {
      expect(
        turnsTowards(const CellPosition(column: 2, row: 4)),
        closeTo(-0.375, 0.0001),
      );
    });

    test('given the victim is to the left, then the direction is left', () {
      expect(
        turnsTowards(const CellPosition(column: 2, row: 3)),
        closeTo(-0.25, 0.0001),
      );
    });

    test('given the victim is above and to the left, then the direction is '
        'up-left', () {
      expect(
        turnsTowards(const CellPosition(column: 2, row: 2)),
        closeTo(-0.125, 0.0001),
      );
    });
  });
}
