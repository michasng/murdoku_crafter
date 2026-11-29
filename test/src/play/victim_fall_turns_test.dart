import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/play/index.dart';

void main() {
  group('victimFallTurns', () {
    const victimCell = CellPosition(column: 3, row: 3);

    double fallTurnsFrom(CellPosition murdererCell) =>
        victimFallTurns(murdererCell: murdererCell, victimCell: victimCell);

    test('given the murderer is below, then the victim topples up', () {
      expect(fallTurnsFrom(const CellPosition(column: 3, row: 4)), 0);
    });

    test('given the murderer is below and to the right, then the victim '
        'topples up-left', () {
      expect(
        fallTurnsFrom(const CellPosition(column: 4, row: 4)),
        closeTo(-0.125, 0.0001),
      );
    });

    test(
      'given the murderer is to the right, then the victim topples left',
      () {
        expect(
          fallTurnsFrom(const CellPosition(column: 4, row: 3)),
          closeTo(-0.25, 0.0001),
        );
      },
    );

    test('given the murderer is above and to the right, then the victim '
        'topples down-left', () {
      expect(
        fallTurnsFrom(const CellPosition(column: 4, row: 2)),
        closeTo(-0.375, 0.0001),
      );
    });

    test('given the murderer is above, then the victim topples down', () {
      expect(
        fallTurnsFrom(const CellPosition(column: 3, row: 2)),
        closeTo(0.5, 0.0001),
      );
    });

    test('given the murderer is above and to the left, then the victim '
        'topples down-right', () {
      expect(
        fallTurnsFrom(const CellPosition(column: 2, row: 2)),
        closeTo(0.375, 0.0001),
      );
    });

    test(
      'given the murderer is to the left, then the victim topples right',
      () {
        expect(
          fallTurnsFrom(const CellPosition(column: 2, row: 3)),
          closeTo(0.25, 0.0001),
        );
      },
    );

    test('given the murderer is below and to the left, then the victim '
        'topples up-right', () {
      expect(
        fallTurnsFrom(const CellPosition(column: 2, row: 4)),
        closeTo(0.125, 0.0001),
      );
    });
  });
}
