import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/solver/condition_rule.dart';
import 'package:murdoku_crafter/src/internal/solver/solver_context.dart';

import '../../solver/build_test_puzzle.dart';
import '../../solver/segments_as_text.dart';

void main() {
  group('ConditionRule', () {
    const rule = ConditionRule();
    const chairCell = CellPosition(column: 1, row: 1);
    const plainCell = CellPosition(column: 0, row: 0);

    SolverContext contextOf(List<Character> characters) => SolverContext(
      buildTestPuzzle(
        roomRows: ['aa', 'aa'],
        objects: {chairCell: ObjectType.flower},
        characters: characters,
      ),
    );

    test('given a clue that fails on a cell, then that cell is ruled out '
        'for its owner', () {
      final context = contextOf([
        anton(onObjectClue(ObjectType.flower)),
        bianka(),
      ]);

      final deductions = rule.deduce(context, {
        antonId: {chairCell, plainCell},
        biankaId: {chairCell, plainCell},
      });

      expect(deductions, hasLength(1));
      expect(deductions.single.characterId, antonId);
      expect(deductions.single.excludedCells, {plainCell});
    });

    test('given a clue that fails, then the texts name its owner in bold '
        'without cells', () {
      final context = contextOf([
        anton(onObjectClue(ObjectType.flower)),
        bianka(),
      ]);

      final deduction = rule.deduce(context, {
        antonId: {chairCell, plainCell},
        biankaId: {chairCell, plainCell},
      }).single;

      expect(deduction.title.first, const TextSegment.bold('Anton'));
      expect(segmentsAsText(deduction.title), startsWith('Anton: Er war '));
      expect(
        segmentsAsText(deduction.subtitle),
        'Auf die anderen Felder trifft der Hinweis von Anton nicht zu.',
      );
    });

    test('given a clue of a woman, then the title starts with "Sie war"', () {
      final context = contextOf([
        anton(),
        bianka(onObjectClue(ObjectType.flower)),
      ]);

      final deduction = rule.deduce(context, {
        antonId: {chairCell, plainCell},
        biankaId: {chairCell, plainCell},
      }).single;

      expect(segmentsAsText(deduction.title), startsWith('Bianka: Sie war '));
    });

    test('given nobody has a clue, then nothing is ruled out', () {
      final context = contextOf([anton(), bianka()]);

      final deductions = rule.deduce(context, {
        antonId: {chairCell, plainCell},
        biankaId: {chairCell, plainCell},
      });

      expect(deductions, isEmpty);
    });

    test('given a clue that holds on every option, then nothing is ruled '
        'out', () {
      final context = contextOf([
        anton(onObjectClue(ObjectType.flower)),
        bianka(),
      ]);

      final deductions = rule.deduce(context, {
        antonId: {chairCell},
        biankaId: {chairCell, plainCell},
      });

      expect(deductions, isEmpty);
    });

    test('given a negated alone-with clue and one referenced person is '
        'elsewhere, then nothing is ruled out', () {
      final context = SolverContext(
        buildTestPuzzle(
          roomRows: ['aaaaa', 'aaaaa', 'aaaaa', 'bbbbb', 'bbbbb'],
          characters: [
            anton(
              Clue([
                AloneWithCondition(
                  persons: const [NamedPerson(biankaId), NamedPerson(carlaId)],
                  isNegated: true,
                ),
              ]),
            ),
            bianka(),
            carla(),
            otto,
          ],
        ),
      );

      final deductions = rule.deduce(context, {
        antonId: {
          const CellPosition(column: 0, row: 0),
          const CellPosition(column: 0, row: 3),
        },
        biankaId: {const CellPosition(column: 1, row: 1)},
        carlaId: {const CellPosition(column: 1, row: 3)},
        ottoId: {const CellPosition(column: 1, row: 4)},
      });

      expect(deductions, isEmpty);
    });

    test('given a negated alone-with clue and the referenced persons are '
        'certainly alone with him, then those cells are ruled out', () {
      final context = SolverContext(
        buildTestPuzzle(
          roomRows: ['aaaaa', 'aaaaa', 'aaaaa', 'bbbbb', 'bbbbb'],
          characters: [
            anton(
              Clue([
                AloneWithCondition(
                  persons: const [NamedPerson(biankaId), NamedPerson(carlaId)],
                  isNegated: true,
                ),
              ]),
            ),
            bianka(),
            carla(),
            otto,
          ],
        ),
      );

      final deductions = rule.deduce(context, {
        antonId: {
          const CellPosition(column: 0, row: 0),
          const CellPosition(column: 0, row: 3),
        },
        biankaId: {const CellPosition(column: 1, row: 1)},
        carlaId: {const CellPosition(column: 2, row: 1)},
        ottoId: {const CellPosition(column: 1, row: 4)},
      });

      expect(deductions, hasLength(1));
      expect(deductions.single.characterId, antonId);
      expect(deductions.single.excludedCells, {
        const CellPosition(column: 0, row: 0),
      });
    });
  });
}
