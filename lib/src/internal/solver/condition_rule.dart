import '../../domain/index.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'describe_person_condition.dart';
import 'exclusion_collector.dart';
import 'read_tracking_options.dart';
import 'solver_context.dart';

const _difficultyWeight = 1;

/// Rules out the cells where a person's own clue certainly fails.
final class ConditionRule implements DeductionRule {
  /// Creates the rule.
  const ConditionRule();

  @override
  int get difficultyWeight => _difficultyWeight;

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) => [
    for (final character in context.characters)
      for (final condition in character.clue.conditions)
        ..._deduceFromCondition(context, options, character, condition),
  ];

  List<Deduction> _deduceFromCondition(
    SolverContext context,
    CharacterOptions options,
    Character character,
    Condition condition,
  ) {
    final collector = ExclusionCollector(options);
    final trackedOptions = ReadTrackingOptions(options);
    collector.exclude(
      character.id,
      [
        for (final cell in options[character.id] ?? const <CellPosition>{})
          if (condition.evaluate(
                owner: character,
                cell: cell,
                mapFacts: context.mapFacts,
                options: trackedOptions,
              ) ==
              Truth.no)
            cell,
      ],
      title: describePersonCondition(
        character.name,
        condition,
        context.characters,
      ),
      subtitle: [
        const TextSegment.plain(
          'Auf die anderen Felder trifft der Hinweis von ',
        ),
        TextSegment.bold(character.name),
        const TextSegment.plain(' nicht zu.'),
      ],
      readCharacterIds: trackedOptions.readCharacterIds,
    );
    return collector.toDeductions();
  }
}
