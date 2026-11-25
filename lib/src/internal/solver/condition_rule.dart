import '../../domain/index.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'exclusion_collector.dart';
import 'solver_context.dart';

/// Rules out the cells where a person's own clue certainly fails.
final class ConditionRule implements DeductionRule {
  /// Creates the rule.
  const ConditionRule();

  @override
  String get name => 'Hinweis';

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) {
    final collector = ExclusionCollector(context, options);
    for (final character in context.characters) {
      collector.exclude(character.id, [
        for (final cell in options[character.id] ?? const <CellPosition>{})
          if (character.clue.evaluate(
                owner: character,
                cell: cell,
                mapFacts: context.mapFacts,
                options: options,
              ) ==
              Truth.no)
            cell,
      ]);
    }
    return collector.toDeductions();
  }
}
