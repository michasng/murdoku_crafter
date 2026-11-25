import '../../domain/index.dart';
import 'character_options.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'exclusion_collector.dart';
import 'solver_context.dart';

/// Keeps a character who is alone with a companion ("Allein mit") in the
/// companion's area and everyone else out of it.
final class AloneWithRule implements DeductionRule {
  /// Creates the rule.
  const AloneWithRule();

  @override
  String get name => 'Allein mit';

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) {
    final collector = ExclusionCollector(context, options);
    for (final character in context.characters) {
      final clue = character.clue;
      if (clue is! AloneWithClue) continue;
      final companionId = clue.characterId;
      collector.excludeUnsupportedPairs(
        character.id,
        companionId,
        context.mapFacts.areInSameArea,
      );
      for (final other in context.characters) {
        if (other.id == character.id || other.id == companionId) continue;
        for (final pairedId in [character.id, companionId]) {
          collector.excludeUnsupportedPairs(
            pairedId,
            other.id,
            (pairedCell, otherCell) =>
                !context.mapFacts.areInSameArea(pairedCell, otherCell),
          );
        }
      }
    }
    return collector.toDeductions();
  }
}
