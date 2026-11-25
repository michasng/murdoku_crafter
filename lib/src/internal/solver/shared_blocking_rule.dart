import '../../domain/index.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'exclusion_collector.dart';
import 'find_cells_blocked_by_every_option.dart';
import 'solver_context.dart';

/// Blocks, for everyone else, the cells that every option of a character
/// with several options would block.
final class SharedBlockingRule implements DeductionRule {
  /// Creates the rule.
  const SharedBlockingRule();

  @override
  String get name => 'Gemeinsam gesperrt';

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) {
    final collector = ExclusionCollector(context, options);
    final occupiableCells = context.mapFacts.occupiableCells;
    for (final MapEntry(key: characterId, value: cells) in options.entries) {
      if (cells.length < 2) continue;
      final blockedCells = findCellsBlockedByEveryOption(
        occupiableCells,
        cells,
      );
      if (blockedCells.isEmpty) continue;
      for (final otherId in options.keys) {
        if (otherId == characterId) continue;
        collector.exclude(
          otherId,
          blockedCells,
          readCharacterIds: [characterId],
        );
      }
    }
    return collector.toDeductions();
  }
}
