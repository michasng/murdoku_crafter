import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/connected_textures/index.dart';
import 'package:murdoku_maker/src/domain/index.dart';

import 'puzzle_from_rows.dart';

const _center = CellPosition(column: 1, row: 1);

/// The rows of a 3 by 3 puzzle holding a table at [_center] with tables on
/// both sides flanking [corner]; the diagonal cell at [corner] holds
/// [diagonalSymbol].
List<String> _rowsWithFlankedCorner(CellCorner corner, String diagonalSymbol) =>
    switch (corner) {
      // The diagonal cell sits at the map corner of the flanked corner.
      CellCorner.northEast => ['1T$diagonalSymbol', '1TT', '111'],
      CellCorner.southEast => ['111', '1TT', '1T$diagonalSymbol'],
      CellCorner.southWest => [
        '111',
        'TT1',
        '$diagonalSymbol'
            'T1',
      ],
      CellCorner.northWest => [
        '$diagonalSymbol'
            'T1',
        'TT1',
        '111',
      ],
    };

void main() {
  group('connectedObjectCorners', () {
    test('given a table with tables on both sides flanking a corner and an '
        'empty diagonal cell, then that corner shows a pocket', () {
      for (final corner in CellCorner.values) {
        final puzzle = puzzleFromRows(_rowsWithFlankedCorner(corner, '1'));

        expect(connectedObjectCorners(puzzle, _center), {corner});
      }
    });

    test('given a table with the diagonal cell holding the same object in '
        'the same area, then no corner shows a pocket', () {
      for (final corner in CellCorner.values) {
        final puzzle = puzzleFromRows(_rowsWithFlankedCorner(corner, 'T'));

        expect(connectedObjectCorners(puzzle, _center), isEmpty);
      }
    });

    test('given a table with the diagonal cell across a wall, in another '
        'area, then that corner shows a pocket', () {
      for (final corner in CellCorner.values) {
        final puzzle = puzzleFromRows(_rowsWithFlankedCorner(corner, 't'));

        expect(connectedObjectCorners(puzzle, _center), {corner});
      }
    });

    test('given a table with the diagonal cell holding another object '
        'type, then that corner shows a pocket', () {
      for (final corner in CellCorner.values) {
        final puzzle = puzzleFromRows(_rowsWithFlankedCorner(corner, 'C'));

        expect(connectedObjectCorners(puzzle, _center), {corner});
      }
    });

    test('given a two-flank corner at the edge of the map, then that '
        'corner shows a pocket', () {
      final puzzle = puzzleFromRows(['TT', 'T1']);

      expect(
        connectedObjectCorners(puzzle, const CellPosition(column: 0, row: 0)),
        {CellCorner.southEast},
      );
    });

    test('given the inner corner of a 2 by 2 block of tables, then that '
        'corner stays filled and shows no pocket', () {
      final puzzle = puzzleFromRows(['TT1', 'TT1', '111']);

      expect(connectedObjectSides(puzzle, _center), {
        CardinalDirection.north,
        CardinalDirection.west,
      });
      expect(connectedObjectCorners(puzzle, _center), isEmpty);
    });

    test('given a table with a table on only one of a corner\'s flanking '
        'sides, then no corner shows a pocket', () {
      final puzzles = [
        puzzleFromRows(['1T1', '1T1', '111']),
        puzzleFromRows(['111', '1TT', '111']),
        puzzleFromRows(['111', '1T1', '1T1']),
        puzzleFromRows(['111', 'TT1', '111']),
      ];

      for (final puzzle in puzzles) {
        expect(connectedObjectCorners(puzzle, _center), isEmpty);
      }
    });

    test('given a table with tables only on the diagonal cells, then no '
        'side connects and no corner shows a pocket', () {
      final puzzle = puzzleFromRows(['T1T', '1T1', 'T1T']);

      expect(connectedObjectSides(puzzle, _center), isEmpty);
      expect(connectedObjectCorners(puzzle, _center), isEmpty);
    });

    test('given a table with tables on all four sides and empty diagonals, '
        'then all four corners show a pocket', () {
      final puzzle = puzzleFromRows(['1T1', 'TTT', '1T1']);

      expect(connectedObjectCorners(puzzle, _center), {
        CellCorner.northEast,
        CellCorner.southEast,
        CellCorner.southWest,
        CellCorner.northWest,
      });
    });

    test('given a cell without an object, then no corner shows a pocket', () {
      final puzzle = puzzleFromRows(['111', '111', '111']);

      expect(connectedObjectCorners(puzzle, _center), isEmpty);
    });
  });
}
