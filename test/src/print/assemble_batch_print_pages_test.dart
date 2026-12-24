import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/print/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import '../create_test_puzzle.dart';

void main() {
  group('assembleBatchPrintPages', () {
    List<Puzzle> createPuzzles(int count) => [
      for (var index = 1; index <= count; index++)
        createTestPuzzle(id: '$index', name: 'Fall $index'),
    ];

    test(
      'given one puzzle, then pages are numbered puzzle, solution, and sketch '
      'grid',
      () {
        final pages = assembleBatchPrintPages(createPuzzles(1));

        expect(pages.map((page) => page.sheet.runtimeType), [
          PuzzleSheet,
          SolutionSheet,
          SketchGridSheet,
        ]);
        expect(
          pages.first.sheet,
          isA<PuzzleSheet>().having((sheet) => sheet.ordinal, 'ordinal', 1),
        );
      },
    );

    test(
      'given three puzzles, then pages are puzzles, solutions, sketch grids',
      () {
        final pages = assembleBatchPrintPages(createPuzzles(3));

        expect(pages.map((page) => page.sheet.runtimeType), [
          PuzzleSheet,
          PuzzleSheet,
          PuzzleSheet,
          SolutionSheet,
          SketchGridSheet,
        ]);
      },
    );

    test('then puzzle pages carry ordinals in the given order', () {
      final pages = assembleBatchPrintPages(createPuzzles(2));

      final sheets = pages.take(2).map((page) => page.sheet as PuzzleSheet);
      expect(sheets.map((sheet) => sheet.ordinal), [1, 2]);
      expect(sheets.map((sheet) => sheet.puzzle.name), ['Fall 1', 'Fall 2']);
    });

    test('then solutions are chunked by four and only the first is titled', () {
      final pages = assembleBatchPrintPages(createPuzzles(5));

      final solutionSheets = pages
          .map((page) => page.sheet)
          .whereType<SolutionSheet>()
          .toList();
      expect(solutionSheets.map((sheet) => sheet.first), [true, false]);
      expect(
        solutionSheets.map(
          (sheet) => sheet.entries.map((entry) => entry.ordinal),
        ),
        [
          [1, 2, 3, 4],
          [5],
        ],
      );
    });

    test('then sketch grids are chunked by four with ordinals', () {
      final pages = assembleBatchPrintPages(createPuzzles(5));

      final sheets = pages
          .map((page) => page.sheet)
          .whereType<SketchGridSheet>()
          .toList();
      expect(
        sheets.map((sheet) => sheet.entries.map((entry) => entry.ordinal)),
        [
          [1, 2, 3, 4],
          [5],
        ],
      );
    });

    test('then only puzzle pages use the puzzle color scheme', () {
      final puzzles = [
        createTestPuzzle(
          id: '1',
          name: 'Fall 1',
        ).copyWith(colorScheme: () => AppColorScheme.sageOat),
        createTestPuzzle(id: '2', name: 'Fall 2'),
      ];

      final pages = assembleBatchPrintPages(puzzles);

      expect(pages.map((page) => page.colorScheme), [
        AppColorScheme.sageOat,
        null,
        null,
        null,
      ]);
    });

    test('given custom horizontal margins, then puzzle and solution pages use '
        'them and sketch grids stay fixed', () {
      const margins = PrintHorizontalMargins(
        leftCentimeters: 2.5,
        rightCentimeters: 0.5,
      );

      final pages = assembleBatchPrintPages(
        createPuzzles(1),
        horizontalMargins: margins,
      );

      expect(pages.map((page) => page.adjustableMargins), [true, true, false]);
      expect(
        pages[0].sheet,
        isA<PuzzleSheet>().having(
          (sheet) => sheet.horizontalMargins,
          'horizontalMargins',
          margins,
        ),
      );
      expect(
        pages[1].sheet,
        isA<SolutionSheet>().having(
          (sheet) => sheet.horizontalMargins,
          'horizontalMargins',
          margins,
        ),
      );
    });
  });
}
