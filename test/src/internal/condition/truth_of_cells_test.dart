import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/condition/truth_of_cells.dart';

void main() {
  group('truthOfCells', () {
    const left = CellPosition(column: 0, row: 0);
    const right = CellPosition(column: 1, row: 0);
    bool isLeft(CellPosition candidate) => candidate == left;

    test('given no candidates, then it certainly fails', () {
      expect(truthOfCells({}, isLeft), Truth.no);
    });

    test('given every candidate holds, then it certainly holds', () {
      expect(truthOfCells({left}, isLeft), Truth.yes);
    });

    test('given only some candidates hold, then it is undecided', () {
      expect(truthOfCells({left, right}, isLeft), Truth.unknown);
    });

    test('given no candidate holds, then it certainly fails', () {
      expect(truthOfCells({right}, isLeft), Truth.no);
    });
  });
}
