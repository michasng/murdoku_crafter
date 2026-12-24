import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/condition/evaluate_in_room_of.dart';

import '../../solver/build_test_puzzle.dart';

void main() {
  group('evaluateInRoomOf', () {
    final mapFacts = GridFacts(
      buildTestPuzzle(
        roomRows: ['aabb', 'aabb', 'ccdd', 'ccdd'],
        characters: [anton(), bianka(), otto],
      ),
    );
    const cell = CellPosition(column: 0, row: 0);
    const sameRoomCell = CellPosition(column: 1, row: 1);
    const otherRoomCell = CellPosition(column: 2, row: 2);
    const otherRoomCellInOtherLine = CellPosition(column: 3, row: 3);

    Truth evaluate(Set<CellPosition> biankaCells) =>
        evaluateInRoomOf(cell, bianka(), mapFacts, {biankaId: biankaCells});

    test('given Bianka can only be in the room, then it certainly holds', () {
      expect(evaluate({sameRoomCell}), Truth.yes);
    });

    test('given Bianka could be in or out of the room, then it is '
        'undecided', () {
      expect(evaluate({sameRoomCell, otherRoomCell}), Truth.unknown);
    });

    test('given Bianka can only be elsewhere, then it certainly fails', () {
      expect(evaluate({otherRoomCell, otherRoomCellInOtherLine}), Truth.no);
    });

    test('given Bianka could only share the row or column, then it '
        'certainly fails', () {
      expect(evaluate({const CellPosition(column: 1, row: 0)}), Truth.no);
    });
  });
}
