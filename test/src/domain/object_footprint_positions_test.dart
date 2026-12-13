import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

void main() {
  group('objectFootprintPositions', () {
    const anchor = CellPosition(column: 2, row: 2);

    test('given a single-cell object, then it returns only the anchor', () {
      expect(
        objectFootprintPositions(
          ObjectType.flower.defaultVariant,
          anchor,
          CardinalDirection.south,
        ),
        const [anchor],
      );
    });

    test(
      'given a bed facing south, then head is at anchor and foot is south',
      () {
        expect(
          objectFootprintPositions(
            ObjectType.bed.defaultVariant,
            anchor,
            CardinalDirection.south,
          ),
          const [
            CellPosition(column: 2, row: 2),
            CellPosition(column: 2, row: 3),
          ],
        );
      },
    );

    test(
      'given a bed facing north, then head is at anchor and foot is north',
      () {
        expect(
          objectFootprintPositions(
            ObjectType.bed.defaultVariant,
            anchor,
            CardinalDirection.north,
          ),
          const [
            CellPosition(column: 2, row: 2),
            CellPosition(column: 2, row: 1),
          ],
        );
      },
    );

    test(
      'given a bed facing east, then head is at anchor and foot is east',
      () {
        expect(
          objectFootprintPositions(
            ObjectType.bed.defaultVariant,
            anchor,
            CardinalDirection.east,
          ),
          const [
            CellPosition(column: 2, row: 2),
            CellPosition(column: 3, row: 2),
          ],
        );
      },
    );

    test(
      'given a bed facing west, then head is at anchor and foot is west',
      () {
        expect(
          objectFootprintPositions(
            ObjectType.bed.defaultVariant,
            anchor,
            CardinalDirection.west,
          ),
          const [
            CellPosition(column: 2, row: 2),
            CellPosition(column: 1, row: 2),
          ],
        );
      },
    );
  });
}
