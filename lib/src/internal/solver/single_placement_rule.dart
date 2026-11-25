import '../../domain/index.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'exclusion_collector.dart';
import 'find_cells_blocked_by_every_option.dart';
import 'solver_context.dart';

const _difficultyWeight = 1;

/// Places a character with a single cell left, which blocks its row and
/// column for everyone else.
final class SinglePlacementRule implements DeductionRule {
  /// Creates the rule.
  const SinglePlacementRule();

  @override
  int get difficultyWeight => _difficultyWeight;

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) {
    final collector = ExclusionCollector(options);
    final occupiableCells = context.mapFacts.occupiableCells;
    for (final MapEntry(key: characterId, value: cells) in options.entries) {
      if (cells.length != 1) continue;
      final blockedCells = findCellsBlockedByEveryOption(
        occupiableCells,
        cells,
      );
      for (final otherId in options.keys) {
        if (otherId == characterId) continue;
        collector.exclude(
          otherId,
          blockedCells,
          title: [
            TextSegment.bold(context.nameOf(characterId)),
            const TextSegment.plain(' ist platziert'),
          ],
          subtitle: [
            const TextSegment.plain('Für '),
            TextSegment.bold(context.nameOf(characterId)),
            const TextSegment.plain(' ist nur noch ein Feld möglich.'),
          ],
          readCharacterIds: [characterId],
        );
      }
    }
    return collector.toDeductions();
  }
}
