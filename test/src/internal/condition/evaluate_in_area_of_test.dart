import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/condition/evaluate_in_area_of.dart';

import '../../solver/build_test_puzzle.dart';

void main() {
  group('evaluateInAreaOf', () {
    final gridFacts = GridFacts(
      buildTestPuzzle(
        areaRows: ['aabb', 'aabb', 'ccdd', 'ccdd'],
        persons: [anton(), bianka(), otto],
      ),
    );
    const cell = CellPosition(column: 0, row: 0);
    const sameAreaCell = CellPosition(column: 1, row: 1);
    const otherAreaCell = CellPosition(column: 2, row: 2);
    const otherAreaCellInOtherLine = CellPosition(column: 3, row: 3);

    Truth evaluate(Set<CellPosition> biankaCells) =>
        evaluateInAreaOf(cell, bianka(), gridFacts, {biankaId: biankaCells});

    test('given Bianka can only be in the area, then it certainly holds', () {
      expect(evaluate({sameAreaCell}), Truth.yes);
    });

    test('given Bianka could be in or out of the area, then it is '
        'undecided', () {
      expect(evaluate({sameAreaCell, otherAreaCell}), Truth.unknown);
    });

    test('given Bianka can only be elsewhere, then it certainly fails', () {
      expect(evaluate({otherAreaCell, otherAreaCellInOtherLine}), Truth.no);
    });

    test('given Bianka could only share the row or column, then it '
        'certainly fails', () {
      expect(evaluate({const CellPosition(column: 1, row: 0)}), Truth.no);
    });
  });
}
