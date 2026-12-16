import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/internal/solver/backtracking_search.dart';
import 'package:murdoku_crafter/src/internal/solver/condition_rule.dart';
import 'package:murdoku_crafter/src/internal/solver/single_placement_rule.dart';
import 'package:murdoku_crafter/src/internal/solver/solver_context.dart';
import 'package:murdoku_crafter/src/internal/solver/solver_yielder.dart';
import 'package:murdoku_crafter/src/solver/cancellation_token.dart';

import '../../solver/build_test_puzzle.dart';

void main() {
  group('BacktrackingSearch', () {
    test('when cancelled during a yield, then search stops before finding '
        'solutions', () async {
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
}
