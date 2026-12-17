import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

SolverStep _step(SolverStepKind kind) => SolverStep(
  kind: kind,
  title: const [],
  subtitle: const [],
  characterId: null,
  cells: const {},
  optionsByCharacterId: const {},
);

void main() {
  group('SolverResult', () {
    group('assumptionsRequired', () {
      test('is false when steps only contain deductions and placements', () {
        final result = SolverResult(
          status: SolverStatus.unique,
          solutions: const [],
          steps: [
            _step(SolverStepKind.deduction),
            _step(SolverStepKind.placement),
          ],
        );

        expect(result.assumptionsRequired, isFalse);
      });

      test('is true when steps contain a hypothesis', () {
        final result = SolverResult(
          status: SolverStatus.unique,
          solutions: const [],
          steps: [
            _step(SolverStepKind.deduction),
            _step(SolverStepKind.hypothesis),
            _step(SolverStepKind.placement),
          ],
        );

        expect(result.assumptionsRequired, isTrue);
      });

      test('is true when steps contain a guess', () {
        final result = SolverResult(
          status: SolverStatus.unique,
          solutions: const [],
          steps: [
            _step(SolverStepKind.guess),
            _step(SolverStepKind.placement),
          ],
        );

        expect(result.assumptionsRequired, isTrue);
      });
    });
  });
}
