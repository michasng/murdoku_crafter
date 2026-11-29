import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/play/index.dart';

void main() {
  group('bloodSplashCells', () {
    const victimCell = CellPosition(column: 2, row: 2);

    Set<CellPosition> splashOf(
      int seed, {
      CellPosition victim = victimCell,
      int columnCount = 5,
      int rowCount = 5,
    }) => bloodSplashCells(
      seed: seed,
      victimCell: victim,
      columnCount: columnCount,
      rowCount: rowCount,
    );

    test("given any seed, then the victim's cell is always splashed", () {
      for (var seed = 0; seed < 100; seed++) {
        expect(splashOf(seed), contains(victimCell));
      }
    });

    test('given any seed, then only cells beside the victim are splashed', () {
      for (var seed = 0; seed < 100; seed++) {
        for (final cell in splashOf(seed)) {
          expect((cell.column - victimCell.column).abs(), lessThanOrEqualTo(1));
          expect((cell.row - victimCell.row).abs(), lessThanOrEqualTo(1));
        }
      }
    });

    test("given a victim at the map's corner, then only cells inside the map "
        'are splashed', () {
      const cornerCell = CellPosition(column: 0, row: 0);

      for (var seed = 0; seed < 100; seed++) {
        for (final cell in splashOf(
          seed,
          victim: cornerCell,
          columnCount: 4,
          rowCount: 4,
        )) {
          expect(cell.column, inInclusiveRange(0, 3));
          expect(cell.row, inInclusiveRange(0, 3));
        }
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
