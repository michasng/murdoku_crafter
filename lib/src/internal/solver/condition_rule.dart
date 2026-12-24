import '../../domain/index.dart';
import '../../solver/condition_reference.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'describe_person_condition.dart';
import 'exclusion_collector.dart';
import 'read_tracking_options.dart';
import 'solver_context.dart';

final class ConditionRule implements DeductionRule {
  const ConditionRule();

  @override
  int get difficultyWeight => 1;

  @override
  List<Deduction> deduce(SolverContext context, PersonOptions options) => [
    for (final person in context.persons)
      for (final (conditionIndex, condition) in person.clue.conditions.indexed)
        ..._deduceFromCondition(
          context,
          options,
          person,
          condition,
          ConditionReference(
            personId: person.id,
            conditionIndex: conditionIndex,
          ),
        ),
  ];

  List<Deduction> _deduceFromCondition(
    SolverContext context,
    PersonOptions options,
    Person person,
    Condition condition,
    ConditionReference conditionReference,
  ) {
    final collector = ExclusionCollector(options);
    final trackedOptions = ReadTrackingOptions(options);
    collector.exclude(
      person.id,
      [
        for (final cell in options[person.id] ?? const <CellPosition>{})
          if (condition.evaluate(
                owner: person,
                cell: cell,
                gridFacts: context.gridFacts,
                options: trackedOptions,
              ) ==
              Truth.no)
            cell,
      ],
      title: describePersonCondition(person, condition, context.persons),
      subtitle: [
        const TextSegment.plain(
          'Auf die anderen Felder trifft der Hinweis von ',
        ),
        TextSegment.bold(person.name),
        const TextSegment.plain(' nicht zu.'),
      ],
      readPersonIds: trackedOptions.readPersonIds,
      sourceConditions: [conditionReference],
    );
    return collector.toDeductions();
  }
}
