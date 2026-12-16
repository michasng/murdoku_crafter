import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/internal/solver/backtracking_search.dart';
import 'package:murdoku_crafter/src/internal/solver/condition_rule.dart';
import 'package:murdoku_crafter/src/internal/solver/single_placement_rule.dart';
import 'package:murdoku_crafter/src/internal/solver/solver_context.dart';
import 'package:murdoku_crafter/src/internal/solver/solver_progress_reporter.dart';
import 'package:murdoku_crafter/src/internal/solver/solver_yielder.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

import '../../solver/build_test_puzzle.dart';

void main() {
  group('BacktrackingSearch', () {
    group('when cancelled during a yield', () {
      test('stops before finding solutions', () async {
        final token = CancellationToken();
        var yieldCount = 0;
        final puzzle = buildTestPuzzle(
          roomRows: ['aaa', 'aaa', 'aaa'],
          characters: [anton(), bianka(), otto],
        );
        final search = BacktrackingSearch(
          context: SolverContext(puzzle),
          rules: const [ConditionRule(), SinglePlacementRule()],
          yielder: SolverYielder(
            cancellationToken: token,
            yieldInterval: Duration.zero,
            yieldToEventLoop: () async {
              yieldCount++;
              if (yieldCount == 2) token.cancel();
            },
          ),
        );

        await search.run();

        expect(yieldCount, 2);
        expect(search.solutions, isEmpty);
      });
    });

    group('given a solvable puzzle', () {
      test('reports current placements during search', () async {
        final updates = <SolverProgress>[];
        final puzzle = buildTestPuzzle(
          roomRows: ['aa', 'aa'],
          characters: [anton(inRowClue(0)), otto],
        );
        final search = BacktrackingSearch(
          context: SolverContext(puzzle),
          rules: const [ConditionRule(), SinglePlacementRule()],
          progressReporter: SolverProgressReporter(
            onProgress: updates.add,
            throttleInterval: Duration.zero,
          ),
        );

        await search.run();

        expect(
          updates.any((update) => update.positionsByCharacterId.isNotEmpty),
          isTrue,
        );
        expect(
          updates.every((update) => update.phase == SolverPhase.searching),
          isTrue,
        );
      });
    });
  });
}
