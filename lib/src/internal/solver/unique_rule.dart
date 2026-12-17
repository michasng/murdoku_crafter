import '../../domain/index.dart';
import '../../solver/condition_reference.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'describe_person_condition.dart';
import 'read_tracking_options.dart';
import 'solver_context.dart';

const _difficultyWeight = 2;

final class UniqueRule implements DeductionRule {
  const UniqueRule();

  @override
  int get difficultyWeight => _difficultyWeight;

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) => [
    for (final character in context.characters)
      for (final (conditionIndex, condition)
          in character.clue.conditions.indexed)
        if (condition.isUnique)
          ..._deduceFromCondition(
            context,
            options,
            character,
            condition,
            ConditionReference(
              characterId: character.id,
              conditionIndex: conditionIndex,
            ),
          ),
  ];

  List<Deduction> _deduceFromCondition(
    SolverContext context,
    CharacterOptions options,
    Character character,
    Condition condition,
    ConditionReference conditionReference,
  ) {
    final excludedCellsByCharacterId = <int, Set<CellPosition>>{};
    final readCharacterIds = <int>{};
    for (final other in context.characters) {
      if (other.id == character.id) continue;
      final trackedOptions = ReadTrackingOptions(options);
      final ruledOut = {
        for (final cell in options[other.id] ?? const <CellPosition>{})
          if (condition.evaluate(
                owner: other,
                cell: cell,
                mapFacts: context.mapFacts,
                options: trackedOptions,
              ) ==
              Truth.yes)
            cell,
      };
      if (ruledOut.isEmpty) continue;
      excludedCellsByCharacterId[other.id] = ruledOut;
      readCharacterIds.addAll(trackedOptions.readCharacterIds);
    }
    if (excludedCellsByCharacterId.isEmpty) return const [];
    return [
      Deduction(
        excludedCellsByCharacterId: excludedCellsByCharacterId,
        title: describePersonCondition(
          character,
          condition,
          context.characters,
        ),
        subtitle: [
          const TextSegment.plain('Niemand außer '),
          TextSegment.bold(character.name),
          const TextSegment.plain(' kann diese Bedingung erfüllen.'),
        ],
        readCharacterIds: readCharacterIds,
        sourceConditions: {conditionReference},
      ),
    ];
  }
}
