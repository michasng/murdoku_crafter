import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/solver/deduction.dart';
import 'package:murdoku_crafter/src/internal/solver/human_log_builder.dart';
import 'package:murdoku_crafter/src/internal/solver/solver_context.dart';
import 'package:murdoku_crafter/src/internal/solver/solver_yielder.dart';
import 'package:murdoku_crafter/src/solver/cancellation_token.dart';
import 'package:murdoku_crafter/src/solver/solver_step_kind.dart';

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
    test(
      'given two deductions rule out different cells for a person, then '
      'that person\'s placement step has both deductions as premises',
      () async {
        final puzzle = buildTestPuzzle(
          roomRows: ['aa', 'aa'],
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

        final steps = await builder.build();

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
        expect(
          antonPlacement.premises,
          unorderedEquals([rule1Step, rule2Step]),
        );
      },
    );

    test('given a placement blocks another person\'s cells, then the blocked '
        'person\'s placement relies on the blocking placement step', () async {
      final puzzle = buildTestPuzzle(
        roomRows: ['aaa', 'aaa', 'aaa'],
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

      final steps = await builder.build();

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

    test(
      'given a hypothesis immediately leaves another person with no cells, '
      'then the hypothesis relies only on that person\'s prior steps',
      () async {
        final puzzle = buildTestPuzzle(
          roomRows: ['aaa', 'aaa', 'aaa'],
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

        final steps = await builder.build();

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
        expect(
          antonPlacement.premises,
          unorderedEquals([antonClue, hypothesis]),
        );
      },
    );

    test('given a hypothesis refutation relies on an unlogged deduction '
        'reading another person, then its premises include that person\'s '
        'prior steps', () async {
      final puzzle = buildTestPuzzle(
        roomRows: ['aaa', 'aaa', 'aaa'],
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

      final steps = await builder.build();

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

    test('given a deduction reads a person with an unrelated prior step, then '
        'only the required premise is kept', () async {
      final puzzle = buildTestPuzzle(
        roomRows: ['aaa', 'aaa', 'aaa'],
        characters: [anton(), bianka(), carla()],
      );
      final builder = HumanLogBuilder(
        context: SolverContext(puzzle),
        rules: [
          DeductionRuleFake((context, options) {
            final antonOptions = options[antonId] ?? const {};
            if (!antonOptions.contains(_cell20)) return const [];
            return [
              _deduction(
                characterId: antonId,
                excludedCells: {_cell20},
                title: 'Anton unrelated',
              ),
            ];
          }),
          DeductionRuleFake((context, options) {
            final toExclude = {
              for (final cell in options[antonId] ?? const <CellPosition>{})
                if (cell.row != 0) cell,
            };
            if (toExclude.isEmpty) return const [];
            return [
              _deduction(
                characterId: antonId,
                excludedCells: toExclude,
                title: 'Anton in row 0',
              ),
            ];
          }),
          DeductionRuleFake((context, options) {
            final antonOptions = options[antonId] ?? const {};
            if (antonOptions.any((cell) => cell.row != 0)) return const [];
            final toExclude = {
              for (final cell in options[biankaId] ?? const <CellPosition>{})
                if (cell.row == 0) cell,
            };
            if (toExclude.isEmpty) return const [];
            return [
              _deduction(
                characterId: biankaId,
                excludedCells: toExclude,
                title: 'Bianka not in row 0',
                readCharacterIds: {antonId},
              ),
            ];
          }),
          DeductionRuleFake((context, options) {
            final toExclude = {
              for (final cell in options[antonId] ?? const <CellPosition>{})
                if (cell.column != 0) cell,
            };
            if (toExclude.isEmpty) return const [];
            return [
              _deduction(
                characterId: antonId,
                excludedCells: toExclude,
                title: 'Anton in column 0',
              ),
            ];
          }),
          DeductionRuleFake((context, options) {
            final toExclude = {
              for (final cell in options[biankaId] ?? const <CellPosition>{})
                if (cell != _cell11) cell,
            };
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

      final steps = await builder.build();

      final antonInRow0 = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Anton in row 0',
      );
      final biankaNotInRow0 = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Bianka not in row 0',
      );
      expect(biankaNotInRow0.premises, [antonInRow0]);
    });

    test(
      'given a chain of deductions leads to a placement, then required '
      'transitive premises are kept while unrelated steps are dropped',
      () async {
        final puzzle = buildTestPuzzle(
          roomRows: ['aaa', 'aaa', 'aaa'],
          characters: [anton(), bianka(), carla()],
        );
        final builder = HumanLogBuilder(
          context: SolverContext(puzzle),
          rules: [
            DeductionRuleFake((context, options) {
              final antonOptions = options[antonId] ?? const {};
              if (!antonOptions.contains(_cell20)) return const [];
              return [
                _deduction(
                  characterId: antonId,
                  excludedCells: {_cell20},
                  title: 'Anton unrelated',
                ),
              ];
            }),
            DeductionRuleFake((context, options) {
              final toExclude = {
                for (final cell in options[antonId] ?? const <CellPosition>{})
                  if (cell.row != 0) cell,
              };
              if (toExclude.isEmpty) return const [];
              return [
                _deduction(
                  characterId: antonId,
                  excludedCells: toExclude,
                  title: 'Anton in row 0',
                ),
              ];
            }),
            DeductionRuleFake((context, options) {
              final antonOptions = options[antonId] ?? const {};
              if (antonOptions.any((cell) => cell.row != 0)) return const [];
              final toExclude = {
                for (final cell in options[biankaId] ?? const <CellPosition>{})
                  if (cell.row == 0) cell,
              };
              if (toExclude.isEmpty) return const [];
              return [
                _deduction(
                  characterId: biankaId,
                  excludedCells: toExclude,
                  title: 'Bianka from Anton',
                  readCharacterIds: {antonId},
                ),
              ];
            }),
            DeductionRuleFake((context, options) {
              final biankaOptions = options[biankaId] ?? const {};
              if (biankaOptions.any((cell) => cell.row == 0)) return const [];
              final toExclude = (options[carlaId] ?? const {}).difference({
                _cell22,
              });
              if (toExclude.isEmpty) return const [];
              return [
                _deduction(
                  characterId: carlaId,
                  excludedCells: toExclude,
                  title: 'Carla from Bianka',
                  readCharacterIds: {biankaId},
                ),
              ];
            }),
            DeductionRuleFake((context, options) {
              final toExclude = {
                for (final cell in options[antonId] ?? const <CellPosition>{})
                  if (cell != _cell00) cell,
              };
              if (toExclude.isEmpty) return const [];
              return [
                _deduction(
                  characterId: antonId,
                  excludedCells: toExclude,
                  title: 'Anton clue',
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

        final steps = await builder.build();

        final antonUnrelated = steps.singleWhere(
          (step) => segmentsAsText(step.title) == 'Anton unrelated',
        );
        final antonInRow0 = steps.singleWhere(
          (step) => segmentsAsText(step.title) == 'Anton in row 0',
        );
        final biankaFromAnton = steps.singleWhere(
          (step) => segmentsAsText(step.title) == 'Bianka from Anton',
        );
        final carlaFromBianka = steps.singleWhere(
          (step) => segmentsAsText(step.title) == 'Carla from Bianka',
        );
        final carlaPlacement = steps.singleWhere(
          (step) =>
              step.kind == SolverStepKind.placement &&
              step.characterId == carlaId,
        );
        expect(biankaFromAnton.premises, [antonInRow0]);
        expect(biankaFromAnton.premises, isNot(contains(antonUnrelated)));
        expect(carlaFromBianka.premises, [biankaFromAnton]);
        expect(carlaPlacement.premises, [carlaFromBianka]);
      },
    );

    test('given two prior steps each suffice for a deduction, then only one '
        'of them is kept as a premise', () async {
      final puzzle = buildTestPuzzle(
        roomRows: ['aa', 'aa'],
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
                title: 'Anton not top-right',
              ),
            ];
          }),
          DeductionRuleFake((context, options) {
            final antonOptions = options[antonId] ?? const {};
            if (!antonOptions.contains(_bottomLeft)) return const [];
            return [
              _deduction(
                characterId: antonId,
                excludedCells: {_bottomLeft},
                title: 'Anton not bottom-left',
              ),
            ];
          }),
          DeductionRuleFake((context, options) {
            final antonOptions = options[antonId] ?? const {};
            final missingEither =
                !antonOptions.contains(_topRight) ||
                !antonOptions.contains(_bottomLeft);
            if (!missingEither) return const [];
            final toExclude = (options[biankaId] ?? const {}).difference({
              _bottomRight,
            });
            if (toExclude.isEmpty) return const [];
            return [
              _deduction(
                characterId: biankaId,
                excludedCells: toExclude,
                title: 'Bianka from either',
                readCharacterIds: {antonId},
              ),
            ];
          }),
        ],
        solution: const Solution({antonId: _topLeft, biankaId: _bottomRight}),
      );

      final steps = await builder.build();

      final antonNotTopRight = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Anton not top-right',
      );
      final antonNotBottomLeft = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Anton not bottom-left',
      );
      final biankaFromEither = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Bianka from either',
      );
      expect(biankaFromEither.premises, hasLength(1));
      expect({
        antonNotTopRight,
        antonNotBottomLeft,
      }, contains(biankaFromEither.premises.single));
    });

    test('given a hypothesis refutation runs an unlogged deduction reading a '
        'person with an unneeded prior step, then that unneeded step is '
        'omitted from the hypothesis premises', () async {
      final puzzle = buildTestPuzzle(
        roomRows: ['aaa', 'aaa', 'aaa'],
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
            final carlaOptions = options[carlaId] ?? const {};
            if (!carlaOptions.contains(_cell00)) return const [];
            return [
              _deduction(
                characterId: carlaId,
                excludedCells: {_cell00},
                title: 'Carla unneeded',
              ),
            ];
          }),
          DeductionRuleFake((context, options) {
            final toExclude = {
              for (final cell in options[carlaId] ?? const <CellPosition>{})
                if (cell.row == 2) cell,
            };
            if (toExclude.isEmpty) return const [];
            return [
              _deduction(
                characterId: carlaId,
                excludedCells: toExclude,
                title: 'Carla not in row 2',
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

      final steps = await builder.build();

      final biankaClue = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Bianka clue',
      );
      final carlaUnneeded = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Carla unneeded',
      );
      final carlaNotInRow2 = steps.singleWhere(
        (step) => segmentsAsText(step.title) == 'Carla not in row 2',
      );
      final hypothesis = steps.singleWhere(
        (step) => step.kind == SolverStepKind.hypothesis,
      );
      expect(hypothesis.characterId, antonId);
      expect(hypothesis.cells, {_cell00});
      expect(
        hypothesis.premises,
        unorderedEquals([biankaClue, carlaNotInRow2]),
      );
      expect(hypothesis.premises, isNot(contains(carlaUnneeded)));
    });

    test('when cancelled during a yield, then building stops and returns no '
        'steps', () async {
      final token = CancellationToken();
      var yieldCount = 0;
      final puzzle = buildTestPuzzle(
        roomRows: ['aa', 'aa'],
        characters: [anton(), bianka()],
      );
      final builder = HumanLogBuilder(
        context: SolverContext(puzzle),
        rules: const [],
        solution: const Solution({antonId: _topLeft, biankaId: _bottomRight}),
        yielder: SolverYielder(
          cancellationToken: token,
          yieldInterval: Duration.zero,
          yieldToEventLoop: () async {
            yieldCount++;
            token.cancel();
          },
        ),
      );

      final steps = await builder.build();

      expect(yieldCount, 1);
      expect(steps, isEmpty);
    });
  });
}
