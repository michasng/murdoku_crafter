import '../../domain/index.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'exclusion_collector.dart';
import 'find_cells_blocked_by_every_option.dart';
import 'solver_context.dart';

final class SinglePlacementRule implements DeductionRule {
  const SinglePlacementRule();

  @override
  int get difficultyWeight => 1;

  @override
  List<Deduction> deduce(SolverContext context, PersonOptions options) {
    final collector = ExclusionCollector(options);
    final occupiableCells = context.gridFacts.occupiableCells;
    for (final MapEntry(key: personId, value: cells) in options.entries) {
      if (cells.length != 1) continue;
      final blockedCells = findCellsBlockedByEveryOption(
        occupiableCells,
        cells,
      );
      for (final otherId in options.keys) {
        if (otherId == personId) continue;
        collector.exclude(
          otherId,
          blockedCells,
          title: [
            TextSegment.bold(context.nameOf(personId)),
            const TextSegment.plain(' ist platziert'),
          ],
          subtitle: [
            const TextSegment.plain('Für '),
            TextSegment.bold(context.nameOf(personId)),
            const TextSegment.plain(' ist nur noch ein Feld möglich.'),
          ],
          readPersonIds: [personId],
        );
      }
    }
    return collector.toDeductions();
  }
}
