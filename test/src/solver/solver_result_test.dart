import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/solver/index.dart';

SolverStep _step(SolverStepKind kind) => SolverStep(
  kind: kind,
  characterId: 0,
  cells: const {},
  title: const [TextSegment.plain('Schritt')],
  subtitle: const [TextSegment.plain('Grund')],
  optionsByCharacterId: const {},
);

void main() {
  group('SolverResult', () {
    group('assumptionsRequired', () {
      test('returns false when there are no steps', () {
        const result = SolverResult(
          status: SolverStatus.unique,
          solutions: [],
          steps: [],
        );

        expect(result.assumptionsRequired, isFalse);
      });

      test('returns false when all steps are deductions or placements', () {
        final result = SolverResult(
          status: SolverStatus.unique,
          solutions: const [],
          steps: [
            _step(SolverStepKind.deduction),
            _step(SolverStepKind.placement),
            _step(SolverStepKind.solution),
          ],
        );

        expect(result.assumptionsRequired, isFalse);
      });

      for (final kind in const [
        SolverStepKind.hypothesis,
        SolverStepKind.guess,
      ]) {
        test('returns true when steps contain a ${kind.name} step', () {
          final result = SolverResult(
            status: SolverStatus.unique,
            solutions: const [],
            steps: [
              _step(SolverStepKind.deduction),
              _step(kind),
              _step(SolverStepKind.placement),
            ],
          );

          expect(result.assumptionsRequired, isTrue);
        });
      }
    });
  });
}
