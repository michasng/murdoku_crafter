import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

import '../solver/build_test_puzzle.dart';

void main() {
  group('findMurderer', () {
    final puzzle = buildTestPuzzle(
      roomRows: ['abb', 'bbb', 'bbb'],
      characters: [anton(), bianka(), otto],
    );

    test('given a solution, then it is the suspect in the victim\'s room', () {
      final solution = Solution({
        antonId: const CellPosition(column: 0, row: 0),
        biankaId: const CellPosition(column: 2, row: 2),
        ottoId: const CellPosition(column: 1, row: 1),
      });

      expect(findMurderer(puzzle, solution), bianka());
    });

    test('given no suspect shares the victim\'s room, then there is none', () {
      final solution = Solution({
        antonId: const CellPosition(column: 1, row: 1),
        biankaId: const CellPosition(column: 2, row: 2),
        ottoId: const CellPosition(column: 0, row: 0),
      });

      expect(findMurderer(puzzle, solution), isNull);
    });
  });
}
