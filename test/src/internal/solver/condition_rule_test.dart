import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/internal/solver/condition_rule.dart';
import 'package:murdoku_maker/src/internal/solver/solver_context.dart';

import '../../solver/build_test_puzzle.dart';
import '../../solver/segments_as_text.dart';

void main() {
  group('ConditionRule', () {
    const rule = ConditionRule();
    const chairCell = CellPosition(column: 1, row: 1);
    const plainCell = CellPosition(column: 0, row: 0);

    SolverContext contextOf(List<Character> characters) => SolverContext(
      buildTestPuzzle(
        areaRows: ['aa', 'aa'],
        objects: {chairCell: ObjectType.chair},
        characters: characters,
      ),
    );

    test('given a clue that fails on a cell, then that cell is ruled out '
        'for its owner', () {
      final context = contextOf([
        anton(onObjectClue(ObjectType.chair)),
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
        anton(onObjectClue(ObjectType.chair)),
        bianka(),
      ]);

      final deduction = rule.deduce(context, {
        antonId: {chairCell, plainCell},
        biankaId: {chairCell, plainCell},
      }).single;

      expect(deduction.title.first, const TextSegment.bold('Anton'));
      expect(segmentsAsText(deduction.title), startsWith('Anton war '));
      expect(
        segmentsAsText(deduction.subtitle),
        'Auf die anderen Felder trifft der Hinweis von Anton nicht zu.',
      );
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
        anton(onObjectClue(ObjectType.chair)),
        bianka(),
      ]);

      final deductions = rule.deduce(context, {
        antonId: {chairCell},
        biankaId: {chairCell, plainCell},
      });

      expect(deductions, isEmpty);
    });
  });
}
