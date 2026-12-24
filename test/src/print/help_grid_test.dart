import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/print/index.dart';

void main() {
  group('HelpGrid', () {
    group('when parsing areas and markers', () {
      test('reads dimensions, areas, markers, and windows', () {
        const window = CellEdge.vertical(nextColumnIndex: 2, rowIndex: 1);
        final grid = HelpGrid.parse(
          areas: const ['001', '011'],
          markers: const ['axv', 'boO'],
          windows: const [window],
        );

        expect(grid.columnCount, 3);
        expect(grid.rowCount, 2);
        expect(grid.areas, {
          const CellPosition(column: 0, row: 0): HelpGridArea.white,
          const CellPosition(column: 1, row: 0): HelpGridArea.white,
          const CellPosition(column: 2, row: 0): HelpGridArea.green,
          const CellPosition(column: 0, row: 1): HelpGridArea.white,
          const CellPosition(column: 1, row: 1): HelpGridArea.green,
          const CellPosition(column: 2, row: 1): HelpGridArea.green,
        });
        expect(grid.markers, {
          const CellPosition(column: 0, row: 0): HelpGridMarker.personA,
          const CellPosition(column: 1, row: 0): HelpGridMarker.exclusion,
          const CellPosition(column: 2, row: 0): HelpGridMarker.check,
          const CellPosition(column: 0, row: 1): HelpGridMarker.personB,
          const CellPosition(column: 1, row: 1): HelpGridMarker.dot,
          const CellPosition(column: 2, row: 1): HelpGridMarker.object,
        });
        expect(grid.windows, [window]);
      });

      test('omits absent cells and blank markers', () {
        final grid = HelpGrid.parse(
          areas: const ['000', '.0.'],
          markers: const ['o o', ' o '],
        );

        expect(grid.areas.keys, {
          const CellPosition(column: 0, row: 0),
          const CellPosition(column: 1, row: 0),
          const CellPosition(column: 2, row: 0),
          const CellPosition(column: 1, row: 1),
        });
        expect(grid.markers.keys, {
          const CellPosition(column: 0, row: 0),
          const CellPosition(column: 2, row: 0),
          const CellPosition(column: 1, row: 1),
        });
      });

      test('rejects mismatched marker dimensions', () {
        expect(
          () => HelpGrid.parse(
            areas: const ['00', '00'],
            markers: const ['  '],
          ),
          throwsArgumentError,
        );
      });

      test('rejects unknown area or marker symbols', () {
        expect(
          () => HelpGrid.parse(areas: const ['02'], markers: const ['  ']),
          throwsArgumentError,
        );
        expect(
          () => HelpGrid.parse(areas: const ['00'], markers: const ['? ']),
          throwsArgumentError,
        );
      });
    });

    group('when computing area edges', () {
      test('includes outer perimeter and edges between different areas only', () {
        final grid = HelpGrid.parse(
          areas: const ['01', '01'],
          markers: const ['  ', '  '],
        );

        expect(grid.areaEdges, {
          // Outer perimeter
          (const Offset(0, 0), const Offset(1, 0)),
          (const Offset(1, 0), const Offset(2, 0)),
          (const Offset(0, 2), const Offset(1, 2)),
          (const Offset(1, 2), const Offset(2, 2)),
          (const Offset(0, 0), const Offset(0, 1)),
          (const Offset(0, 1), const Offset(0, 2)),
          (const Offset(2, 0), const Offset(2, 1)),
          (const Offset(2, 1), const Offset(2, 2)),
          // Internal boundary between white (col 0) and green (col 1)
          (const Offset(1, 0), const Offset(1, 1)),
          (const Offset(1, 1), const Offset(1, 2)),
        });
      });

      test('wraps around absent cells on a T-shaped area', () {
        final grid = HelpGrid.parse(
          areas: const ['000', '.0.'],
          markers: const ['   ', '   '],
        );

        expect(grid.areaEdges, {
          // Top edge
          (const Offset(0, 0), const Offset(1, 0)),
          (const Offset(1, 0), const Offset(2, 0)),
          (const Offset(2, 0), const Offset(3, 0)),
          // Left and right edges of top bar
          (const Offset(0, 0), const Offset(0, 1)),
          (const Offset(3, 0), const Offset(3, 1)),
          // Underside of top bar wings (bordering absent cells)
          (const Offset(0, 1), const Offset(1, 1)),
          (const Offset(2, 1), const Offset(3, 1)),
          // Stem sides and bottom
          (const Offset(1, 1), const Offset(1, 2)),
          (const Offset(2, 1), const Offset(2, 2)),
          (const Offset(1, 2), const Offset(2, 2)),
        });
      });
    });
  });
}
