import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/solver/solver_progress_reporter.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

const _topLeft = CellPosition(column: 0, row: 0);
const _bottomRight = CellPosition(column: 1, row: 1);

void main() {
  group('SolverProgressReporter', () {
    test('throttles same-phase updates until the interval elapses', () {
      final emitted = <SolverProgress>[];
      var now = Duration.zero;
      var buildCalls = 0;
      final reporter = SolverProgressReporter(
        onProgress: emitted.add,
        throttleInterval: const Duration(milliseconds: 200),
        elapsed: () => now,
      );

      reporter.report(
        phase: SolverPhase.searching,
        positionsByCharacterId: () {
          buildCalls++;
          return const {0: _topLeft};
        },
      );
      now = const Duration(milliseconds: 100);
      reporter.report(
        phase: SolverPhase.searching,
        positionsByCharacterId: () {
          buildCalls++;
          return const {0: _bottomRight};
        },
      );
      now = const Duration(milliseconds: 200);
      reporter.report(
        phase: SolverPhase.searching,
        positionsByCharacterId: () {
          buildCalls++;
          return const {0: _bottomRight};
        },
      );

      expect(buildCalls, 2);
      expect(emitted, [
        const SolverProgress(
          phase: SolverPhase.searching,
          positionsByCharacterId: {0: _topLeft},
        ),
        const SolverProgress(
          phase: SolverPhase.searching,
          positionsByCharacterId: {0: _bottomRight},
        ),
      ]);
    });

    test('emits immediately when the phase changes within the interval', () {
      final emitted = <SolverProgress>[];
      var now = Duration.zero;
      final reporter = SolverProgressReporter(
        onProgress: emitted.add,
        throttleInterval: const Duration(milliseconds: 200),
        elapsed: () => now,
      );

      reporter.report(
        phase: SolverPhase.searching,
        positionsByCharacterId: () => const {},
      );
      now = const Duration(milliseconds: 50);
      reporter.report(
        phase: SolverPhase.buildingSolutionPath,
        positionsByCharacterId: () => const {0: _topLeft},
        placedPersonCount: 1,
        totalPersonCount: 3,
      );

      expect(emitted, [
        const SolverProgress(
          phase: SolverPhase.searching,
          positionsByCharacterId: {},
        ),
        const SolverProgress(
          phase: SolverPhase.buildingSolutionPath,
          positionsByCharacterId: {0: _topLeft},
          placedPersonCount: 1,
          totalPersonCount: 3,
        ),
      ]);
    });
  });
}
