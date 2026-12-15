import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/solver/solver_context.dart';
import 'package:murdoku_crafter/src/internal/solver/unique_rule.dart';

import '../../solver/build_test_puzzle.dart';
import '../../solver/segments_as_text.dart';

void main() {
  group('UniqueRule', () {
    const rule = UniqueRule();
    const chairCell = CellPosition(column: 1, row: 1);
    const plainCell = CellPosition(column: 0, row: 0);

    SolverContext contextOf(Clue antonClue) => SolverContext(
      buildTestPuzzle(
        roomRows: ['aa', 'aa'],
        objects: {chairCell: ObjectType.flower},
        characters: [anton(antonClue), bianka(), otto],
      ),
    );

    final options = {
      antonId: {chairCell, plainCell},
      biankaId: {chairCell, plainCell},
      ottoId: {chairCell, plainCell},
    };

    test('given a unique condition, then every other person is ruled out '
        'where it holds in a single bundled deduction', () {
      final context = contextOf(
        onObjectClue(ObjectType.flower, isUnique: true),
      );

      final deductions = rule.deduce(context, options);

      expect(deductions, hasLength(1));
      expect(deductions.single.excludedCellsByCharacterId, {
        biankaId: {chairCell},
        ottoId: {chairCell},
      });
    });

    test('given a unique condition, then the texts name its owner', () {
      final context = contextOf(
        onObjectClue(ObjectType.flower, isUnique: true),
      );

      final deduction = rule.deduce(context, options).single;

      expect(deduction.title.first, const TextSegment.bold('Anton'));
      expect(
        segmentsAsText(deduction.title),
        'Anton: Er war die einzige Person auf einer Blume',
      );
      expect(
        segmentsAsText(deduction.subtitle),
        'Niemand außer Anton kann diese Bedingung erfüllen.',
      );
    });

    test('given a unique condition that no other person can match, then '
        'nothing is ruled out', () {
      final context = contextOf(
        onObjectClue(ObjectType.flower, isUnique: true),
      );

      final deductions = rule.deduce(context, {
        antonId: {chairCell, plainCell},
        biankaId: {plainCell},
        ottoId: {plainCell},
      });

      expect(deductions, isEmpty);
    });

    test('given a condition that is not unique, then nothing is ruled '
        'out', () {
      final context = contextOf(onObjectClue(ObjectType.flower));

      expect(rule.deduce(context, options), isEmpty);
    });
  });
}
