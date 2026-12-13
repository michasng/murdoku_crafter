import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/locate_cell.dart';

void main() {
  group('locateCell', () {
    CellPosition? locate(Offset localPosition) => locateCell(
      localPosition,
      columnCount: 3,
      rowCount: 2,
      cellSizePixels: 10,
    );

    test('given a point inside the grid, then its cell is found', () {
      expect(
        locate(const Offset(25, 15)),
        const CellPosition(column: 2, row: 1),
      );
    });

    test('given a point outside the grid, then no cell is found', () {
      expect(locate(const Offset(30, 5)), isNull);
      expect(locate(const Offset(5, -1)), isNull);
    });
  });
}
