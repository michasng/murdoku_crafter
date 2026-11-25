import '../../domain/index.dart';
import 'character_options.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'exclusion_collector.dart';
import 'solver_context.dart';

/// Keeps every other character out of the area of a character who is alone
/// ("Allein").
final class AloneRule implements DeductionRule {
  /// Creates the rule.
  const AloneRule();

  @override
  String get name => 'Allein';

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) {
    final collector = ExclusionCollector(context, options);
    for (final character in context.characters) {
      if (character.clue is! AloneClue) continue;
      for (final other in context.characters) {
        if (other.id == character.id) continue;
        collector.excludeUnsupportedPairs(
          character.id,
          other.id,
          (cell, otherCell) => !context.mapFacts.areInSameArea(cell, otherCell),
        );
      }
    }
    return collector.toDeductions();
  }
}
