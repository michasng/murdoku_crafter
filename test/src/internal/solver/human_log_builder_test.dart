import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/internal/solver/deduction.dart';
import 'package:murdoku_maker/src/internal/solver/human_log_builder.dart';
import 'package:murdoku_maker/src/internal/solver/solver_context.dart';
import 'package:murdoku_maker/src/solver/solver_step_kind.dart';

import '../../solver/build_test_puzzle.dart';
import '../../solver/segments_as_text.dart';
import 'deduction_rule_fake.dart';

const _topLeft = CellPosition(column: 0, row: 0);
const _topRight = CellPosition(column: 1, row: 0);
const _bottomLeft = CellPosition(column: 0, row: 1);
const _bottomRight = CellPosition(column: 1, row: 1);

const _cell00 = CellPosition(column: 0, row: 0);
const _cell11 = CellPosition(column: 1, row: 1);
const _cell22 = CellPosition(column: 2, row: 2);
const _cell01 = CellPosition(column: 0, row: 1);
const _cell02 = CellPosition(column: 0, row: 2);
const _cell12 = CellPosition(column: 1, row: 2);
const _cell20 = CellPosition(column: 2, row: 0);
const _cell21 = CellPosition(column: 2, row: 1);

Deduction _deduction({
  required int characterId,
  required Set<CellPosition> excludedCells,
  required String title,
  Set<int> readCharacterIds = const {},
}) => Deduction(
  characterId: characterId,
  excludedCells: excludedCells,
  title: [TextSegment.plain(title)],
  subtitle: const [],
  readCharacterIds: readCharacterIds,
);

void main() {
  group('HumanLogBuilder', () {
    test('given two deductions rule out different cells for a person, then '
        'that person\'s placement step has both deductions as premises', () {
      final puzzle = buildTestPuzzle(
        areaRows: ['aa', 'aa'],
        characters: [anton(), bianka()],
      );
      final builder = HumanLogBuilder(
        context: SolverContext(puzzle),
        rules: [
          DeductionRuleFake((context, options) {
            final antonOptions = options[antonId] ?? const {};
            if (!antonOptions.contains(_topRight)) return const [];
            return [
              _deduction(
                characterId: antonId,
                excludedCells: {_topRight},
                title: 'Rule 1',
              ),
            ];
          }),
          DeductionRuleFake((context, options) {
            final antonOptions = options[antonId] ?? const {};
            final toExclude = antonOptions.intersection({
              _bottomLeft,
              _bottomRight,
            });
            if (toExclude.isEmpty) return const [];
            return [
              _deduction(
                characterId: antonId,
                excludedCells: toExclude,
                title: 'Rule 2',
              ),
            ];
          }),
        ],
        solution: const Solution({antonId: _topLeft, biankaId: _bottomRight}),
      );

      final steps = builder.build();

      final rule1Step = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Rule 1',
      );
      final rule2Step = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Rule 2',
      );
      final antonPlacement = steps.singleWhere(
        (step) =>
            step.kind == SolverStepKind.placement &&
            step.characterId == antonId,
      );
      expect(antonPlacement.premises, unorderedEquals([rule1Step, rule2Step]));
    });

    test('given a placement blocks another person\'s cells, then the blocked '
        'person\'s placement relies on the blocking placement step', () {
      final puzzle = buildTestPuzzle(
        areaRows: ['aaa', 'aaa', 'aaa'],
        characters: [anton(), bianka(), carla()],
      );
      final builder = HumanLogBuilder(
        context: SolverContext(puzzle),
        rules: [
          DeductionRuleFake((context, options) {
            final toExclude = (options[antonId] ?? const {}).difference({
              _cell00,
            });
            if (toExclude.isEmpty) return const [];
            return [
              _deduction(
                characterId: antonId,
                excludedCells: toExclude,
                title: 'Anton clue',
              ),
            ];
          }),
          DeductionRuleFake((context, options) {
            final toExclude = (options[biankaId] ?? const {}).intersection({
              _cell12,
              _cell21,
              _cell22,
            });
            if (toExclude.isEmpty) return const [];
            return [
              _deduction(
                characterId: biankaId,
                excludedCells: toExclude,
                title: 'Bianka clue',
              ),
            ];
          }),
        ],
        solution: const Solution({
          antonId: _cell00,
          biankaId: _cell11,
          carlaId: _cell22,
        }),
      );

      final steps = builder.build();

      final antonClue = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Anton clue',
      );
      final biankaClue = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Bianka clue',
      );
      final antonPlacement = steps.singleWhere(
        (step) =>
            step.kind == SolverStepKind.placement &&
            step.characterId == antonId,
      );
      final biankaPlacement = steps.singleWhere(
        (step) =>
            step.kind == SolverStepKind.placement &&
            step.characterId == biankaId,
      );
      final carlaPlacement = steps.singleWhere(
        (step) =>
            step.kind == SolverStepKind.placement &&
            step.characterId == carlaId,
      );
      expect(antonPlacement.premises, [antonClue]);
      expect(
        biankaPlacement.premises,
        unorderedEquals([biankaClue, antonPlacement]),
      );
      expect(
        carlaPlacement.premises,
        unorderedEquals([antonPlacement, biankaPlacement]),
      );
    });

    test('given a hypothesis immediately leaves another person with no cells, '
        'then the hypothesis relies only on that person\'s prior steps', () {
      final puzzle = buildTestPuzzle(
        areaRows: ['aaa', 'aaa', 'aaa'],
        characters: [anton(), bianka(), carla()],
      );
      final builder = HumanLogBuilder(
        context: SolverContext(puzzle),
        rules: [
          DeductionRuleFake((context, options) {
            final toExclude = (options[antonId] ?? const {}).difference({
              _cell00,
              _cell11,
            });
            if (toExclude.isEmpty) return const [];
            return [
              _deduction(
                characterId: antonId,
                excludedCells: toExclude,
                title: 'Anton clue',
              ),
            ];
          }),
          DeductionRuleFake((context, options) {
            final toExclude = (options[biankaId] ?? const {}).difference({
              _cell01,
              _cell02,
            });
            if (toExclude.isEmpty) return const [];
            return [
              _deduction(
                characterId: biankaId,
                excludedCells: toExclude,
                title: 'Bianka clue',
              ),
            ];
          }),
          DeductionRuleFake((context, options) {
            final toExclude = (options[carlaId] ?? const {}).intersection({
              _cell22,
            });
            if (toExclude.isEmpty) return const [];
            return [
              _deduction(
                characterId: carlaId,
                excludedCells: toExclude,
                title: 'Carla clue',
              ),
            ];
          }),
        ],
        solution: const Solution({
          antonId: _cell11,
          biankaId: _cell02,
          carlaId: _cell20,
        }),
      );

      final steps = builder.build();

      final antonClue = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Anton clue',
      );
      final biankaClue = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Bianka clue',
      );
      final hypothesis = steps.singleWhere(
        (step) => step.kind == SolverStepKind.hypothesis,
      );
      final antonPlacement = steps.singleWhere(
        (step) =>
            step.kind == SolverStepKind.placement &&
            step.characterId == antonId,
      );
      expect(hypothesis.characterId, antonId);
      expect(hypothesis.cells, {_cell00});
      expect(hypothesis.premises, [biankaClue]);
      expect(antonPlacement.premises, unorderedEquals([antonClue, hypothesis]));
    });

    test('given a hypothesis refutation relies on an unlogged deduction '
        'reading another person, then its premises include that person\'s '
        'prior steps', () {
      final puzzle = buildTestPuzzle(
        areaRows: ['aaa', 'aaa', 'aaa'],
        characters: [anton(), bianka(), carla()],
      );
      final builder = HumanLogBuilder(
        context: SolverContext(puzzle),
        rules: [
          DeductionRuleFake((context, options) {
            final toExclude = (options[antonId] ?? const {}).difference({
              _cell00,
              _cell11,
            });
            if (toExclude.isEmpty) return const [];
            return [
              _deduction(
                characterId: antonId,
                excludedCells: toExclude,
                title: 'Anton clue',
              ),
            ];
          }),
          DeductionRuleFake((context, options) {
            final toExclude = (options[biankaId] ?? const {}).difference({
              _cell02,
              _cell12,
            });
            if (toExclude.isEmpty) return const [];
            return [
              _deduction(
                characterId: biankaId,
                excludedCells: toExclude,
                title: 'Bianka clue',
              ),
            ];
          }),
          DeductionRuleFake((context, options) {
            final toExclude = (options[carlaId] ?? const {}).difference({
              _cell20,
              _cell21,
            });
            if (toExclude.isEmpty) return const [];
            return [
              _deduction(
                characterId: carlaId,
                excludedCells: toExclude,
                title: 'Carla clue',
              ),
            ];
          }),
          DeductionRuleFake((context, options) {
            final antonOptions = options[antonId] ?? const {};
            final biankaOptions = options[biankaId] ?? const {};
            final carlaOptions = options[carlaId] ?? const {};
            final antonIsAt00 =
                antonOptions.length == 1 && antonOptions.contains(_cell00);
            final carlaNotInRow2 = carlaOptions.every((cell) => cell.row != 2);
            if (!antonIsAt00 ||
                !carlaNotInRow2 ||
                !biankaOptions.contains(_cell12)) {
              return const [];
            }
            return [
              _deduction(
                characterId: biankaId,
                excludedCells: {_cell12},
                title: 'Cross deduction',
                readCharacterIds: {antonId, carlaId},
              ),
            ];
          }),
        ],
        solution: const Solution({
          antonId: _cell11,
          biankaId: _cell02,
          carlaId: _cell20,
        }),
      );

      final steps = builder.build();

      final biankaClue = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Bianka clue',
      );
      final carlaClue = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Carla clue',
      );
      final hypothesis = steps.singleWhere(
        (step) => step.kind == SolverStepKind.hypothesis,
      );
      expect(hypothesis.characterId, antonId);
      expect(hypothesis.cells, {_cell00});
      expect(hypothesis.premises, unorderedEquals([biankaClue, carlaClue]));
    });
  });
}
