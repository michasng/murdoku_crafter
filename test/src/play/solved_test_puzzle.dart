import 'package:murdoku_crafter/src/domain/index.dart';

import '../solver/build_test_puzzle.dart';

const antonSolvedCell = CellPosition(column: 1, row: 1);

const biankaSolvedCell = CellPosition(column: 2, row: 2);

const ottoSolvedCell = CellPosition(column: 0, row: 0);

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
