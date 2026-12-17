import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

void main() {
  group('Puzzle', () {
    test('given a 3 by 2 canvas, then its positions are in reading order', () {
      final puzzle = Puzzle(
        id: '1',
        name: 'Villa',
        columnCount: 3,
        rowCount: 2,
        cells: const [
          Cell.empty,
          Cell.empty,
          Cell.empty,
          Cell.empty,
          Cell.empty,
          Cell.empty,
        ],
        roomDefinitions: const [],
        characters: const [],
        status: PuzzleStatus.unchecked,
      );

      expect(puzzle.positions, const [
        CellPosition(column: 0, row: 0),
        CellPosition(column: 1, row: 0),
        CellPosition(column: 2, row: 0),
        CellPosition(column: 0, row: 1),
        CellPosition(column: 1, row: 1),
        CellPosition(column: 2, row: 1),
      ]);
    });

    test('given a cell replacement, then withCellAt updates only that cell '
        'without mutating the original puzzle', () {
      final puzzle = Puzzle(
        id: '1',
        name: 'Villa',
        columnCount: 2,
        rowCount: 2,
        cells: const [Cell.empty, Cell.empty, Cell.empty, Cell.empty],
        roomDefinitions: const [],
        characters: const [],
        status: PuzzleStatus.unchecked,
      );
      const targetPosition = CellPosition(column: 1, row: 1);
      const updatedCell = Cell(roomDefinitionId: 1, roomId: 1);

      final updatedPuzzle = puzzle.withCellAt(targetPosition, updatedCell);

      expect(updatedPuzzle.cellAt(targetPosition), updatedCell);
      expect(
        updatedPuzzle.cellAt(const CellPosition(column: 0, row: 0)),
        Cell.empty,
      );
      expect(puzzle.cellAt(targetPosition), Cell.empty);
    });
  });
}
