import '../../domain/index.dart';
import '../../solver/condition_reference.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'describe_person_condition.dart';
import 'read_tracking_options.dart';
import 'solver_context.dart';

final class UniqueRule implements DeductionRule {
  const UniqueRule();

  @override
  int get difficultyWeight => 2;

  @override
  List<Deduction> deduce(SolverContext context, PersonOptions options) => [
    for (final person in context.persons)
      for (final (conditionIndex, condition) in person.clue.conditions.indexed)
        if (condition.isUnique)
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
    final excludedCellsByPersonId = <int, Set<CellPosition>>{};
    final readPersonIds = <int>{};
    for (final other in context.persons) {
      if (other.id == person.id) continue;
      final trackedOptions = ReadTrackingOptions(options);
      final ruledOut = {
        for (final cell in options[other.id] ?? const <CellPosition>{})
          if (condition.evaluate(
                owner: other,
                cell: cell,
                gridFacts: context.gridFacts,
                options: trackedOptions,
              ) ==
              Truth.yes)
            cell,
      };
      if (ruledOut.isEmpty) continue;
      excludedCellsByPersonId[other.id] = ruledOut;
      readPersonIds.addAll(trackedOptions.readPersonIds);
    }
    if (excludedCellsByPersonId.isEmpty) return const [];
    return [
      Deduction(
        excludedCellsByPersonId: excludedCellsByPersonId,
        title: describePersonCondition(person, condition, context.persons),
        subtitle: [
          const TextSegment.plain('Niemand außer '),
          TextSegment.bold(person.name),
          const TextSegment.plain(' kann diese Bedingung erfüllen.'),
        ],
        readPersonIds: readPersonIds,
        sourceConditions: {conditionReference},
      ),
    ];
  }
}
