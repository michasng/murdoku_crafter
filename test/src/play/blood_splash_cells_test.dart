import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/play/index.dart';

void main() {
  group('bloodSplashCells', () {
    const victimCell = CellPosition(column: 2, row: 2);
    const room = Cell(roomDefinitionId: 0, roomId: 0);
    const shelfCell = Cell(
      roomDefinitionId: 0,
      roomId: 0,
      objectType: ObjectType.bookshelf,
    );
    const emptyCell = Cell();

    Puzzle puzzleOf(List<List<Cell>> rows) => Puzzle(
      id: 'splash',
      name: 'Splash',
      columnCount: rows.first.length,
      rowCount: rows.length,
      cells: [for (final row in rows) ...row],
      roomDefinitions: const [
        RoomDefinition(
          id: 0,
          name: 'Wohnzimmer',
          texture: RoomTexture('gras_ebene'),
        ),
      ],
      characters: const [],
      status: PuzzleStatus.unchecked,
    );

    // A 5 by 5 grid of plain room cells around the victim.
    final plainPuzzle = puzzleOf([
      for (var row = 0; row < 5; row++)
        [for (var column = 0; column < 5; column++) room],
    ]);

    Set<CellPosition> splashOf(
      int seed, {
      CellPosition victim = victimCell,
      Puzzle? puzzle,
    }) => bloodSplashCells(
      seed: seed,
      puzzle: puzzle ?? plainPuzzle,
      victimCell: victim,
    );

    test("given a victim on a plain grid, then the victim's cell is always "
        'splashed', () {
      for (var seed = 0; seed < 100; seed++) {
        expect(splashOf(seed), contains(victimCell));
      }
    });

    test('given a plain grid, then the victim plus the picked adjacent cells '
        'are splashed', () {
      for (var seed = 0; seed < 100; seed++) {
        final splashedCells = splashOf(seed);
        expect(splashedCells.length, 1 + bloodSplashAdjacentCellCount);
        for (final cell in splashedCells) {
          expect((cell.column - victimCell.column).abs(), lessThanOrEqualTo(1));
          expect((cell.row - victimCell.row).abs(), lessThanOrEqualTo(1));
        }
      }
    });

    test("given a victim's cell that holds an object, then it is not "
        'splashed', () {
      final puzzle = puzzleOf([
        for (var row = 0; row < 5; row++)
          [
            for (var column = 0; column < 5; column++)
              if (row == 2 && column == 2) shelfCell else room,
          ],
      ]);

      for (var seed = 0; seed < 100; seed++) {
        expect(splashOf(seed, puzzle: puzzle), isNot(contains(victimCell)));
      }
    });

    test('given cells beside the victim that hold objects or no room, then '
        'they are not splashed', () {
      // The cells beside the victim hold a shelf, a carpet and no room.
      final puzzle = puzzleOf([
        for (var row = 0; row < 5; row++)
          [
            for (var column = 0; column < 5; column++)
              switch (row * 5 + column) {
                16 => shelfCell,
                18 => const Cell(
                  roomDefinitionId: 0,
                  roomId: 0,
                  objectType: ObjectType.rail,
                ),
                11 => emptyCell,
                _ => room,
              },
          ],
      ]);

      const forbiddenCells = [
        CellPosition(column: 1, row: 3),
        CellPosition(column: 3, row: 3),
        CellPosition(column: 1, row: 2),
      ];
      for (var seed = 0; seed < 100; seed++) {
        for (final cell in splashOf(seed, puzzle: puzzle)) {
          expect(forbiddenCells, isNot(contains(cell)));
        }
      }
    });

    test("given a victim at the grid's corner, then only cells inside the grid "
        'are splashed', () {
      const cornerCell = CellPosition(column: 0, row: 0);

      for (var seed = 0; seed < 100; seed++) {
        for (final cell in splashOf(seed, victim: cornerCell)) {
          expect(cell.column, inInclusiveRange(0, 4));
          expect(cell.row, inInclusiveRange(0, 4));
        }
      }
    });

    test('given every cell around the victim holds an object, then the blood '
        'occupies only the victim cell, best effort', () {
      // Every cell beside the victim holds a shelf; the victim's own cell
      // stays plain.
      final puzzle = puzzleOf([
        for (var row = 0; row < 5; row++)
          [
            for (var column = 0; column < 5; column++)
              if (column != 2 || row != 2) shelfCell else room,
          ],
      ]);

      for (var seed = 0; seed < 100; seed++) {
        expect(splashOf(seed, puzzle: puzzle), equals({victimCell}));
      }
    });

    test('given the same seed, then the same cells are splashed', () {
      expect(splashOf(42), equals(splashOf(42)));
    });

    test('given different seeds, then the splashed cells vary', () {
      final patterns = {for (var seed = 0; seed < 20; seed++) splashOf(seed)};

      expect(patterns.length, greaterThan(1));
    });
  });
}
