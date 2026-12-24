import '../../domain/index.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'exclusion_collector.dart';
import 'find_cells_blocked_by_every_option.dart';
import 'solver_context.dart';

final class SharedBlockingRule implements DeductionRule {
  const SharedBlockingRule();

  @override
  int get difficultyWeight => 4;

  @override
  List<Deduction> deduce(SolverContext context, PersonOptions options) {
    final collector = ExclusionCollector(options);
    final occupiableCells = context.gridFacts.occupiableCells;
    for (final MapEntry(key: personId, value: cells) in options.entries) {
      if (cells.length < 2) continue;
      final blockedCells = findCellsBlockedByEveryOption(
        occupiableCells,
        cells,
      );
      if (blockedCells.isEmpty) continue;
      for (final otherId in options.keys) {
        if (otherId == personId) continue;
        collector.exclude(
          otherId,
          blockedCells,
          title: [
            const TextSegment.plain('Ausgeschlossen durch '),
            TextSegment.bold(context.nameOf(personId)),
          ],
          subtitle: [
            const TextSegment.plain(
              'Diese Felder könnten nicht besetzt werden, egal wo ',
            ),
            TextSegment.bold(context.nameOf(personId)),
            const TextSegment.plain(' platziert wird.'),
          ],
          readPersonIds: [personId],
        );
      }
    }
    return collector.toDeductions();
  }
}
