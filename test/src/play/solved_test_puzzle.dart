import 'package:murdoku_crafter/src/domain/index.dart';

import '../solver/build_test_puzzle.dart';

/// Anton's cell in the solution of [solvedTestPuzzle].
const antonSolvedCell = CellPosition(column: 1, row: 1);

/// Bianka's cell in the solution of [solvedTestPuzzle].
const biankaSolvedCell = CellPosition(column: 2, row: 2);

/// Otto's cell in the solution of [solvedTestPuzzle].
const ottoSolvedCell = CellPosition(column: 0, row: 0);

/// A valid 3 by 3 puzzle whose solution puts Otto and Anton alone in the
/// top left room, making Anton the murderer; Anton and Bianka know their rows.
final solvedTestPuzzle =
    buildTestPuzzle(
      roomRows: ['aab', 'aab', 'ccc'],
      characters: [anton(inRowClue(1)), bianka(inRowClue(2)), otto],
    ).copyWith(
      status: PuzzleStatus.valid,
      solution: () => const Solution({
        antonId: antonSolvedCell,
        biankaId: biankaSolvedCell,
        ottoId: ottoSolvedCell,
      }),
    );
