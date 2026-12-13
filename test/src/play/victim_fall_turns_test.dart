import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/play/index.dart';

void main() {
  group('victimFallTurns', () {
    const victimCell = CellPosition(column: 3, row: 3);

    double fallTurnsFrom(CellPosition murdererCell) =>
        victimFallTurns(murdererCell: murdererCell, victimCell: victimCell);

    test('given the murderer is straight below, then the victim buckles '
        'into the established clockwise quarter turn', () {
      // A push straight up the token's upright axis cannot tip it any
      // further up in the drawing plane, so the victim still topples.
      expect(fallTurnsFrom(const CellPosition(column: 3, row: 4)), 0.25);
    });

    test('given the murderer in any of the eight surrounding cells, then '
        'the victim always topples visibly', () {
      const surroundingOffsets = [
        (column: -1, row: -1),
        (column: 0, row: -1),
        (column: 1, row: -1),
        (column: 1, row: 0),
        (column: 1, row: 1),
        (column: 0, row: 1),
        (column: -1, row: 1),
        (column: -1, row: 0),
      ];
      for (final offset in surroundingOffsets) {
        expect(
          fallTurnsFrom(
            CellPosition(
              column: victimCell.column + offset.column,
              row: victimCell.row + offset.row,
            ),
          ),
          isNot(0),
        );
      }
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
