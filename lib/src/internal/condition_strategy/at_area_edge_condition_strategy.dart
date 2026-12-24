import '../../domain/index.dart';
import '../../editor/condition_strategy/index.dart';

final class AtAreaEdgeConditionStrategy implements ConditionStrategy {
  const AtAreaEdgeConditionStrategy({required this.label, required this.flags});

  @override
  final String label;

  final ConditionFlags flags;

  @override
  List<ConditionToggle> togglesFor(ConditionFormState state) => const [];

  @override
  List<ConditionField> fieldsFor(
    ConditionFormState state,
    ConditionFormContext context,
  ) => const [];

  @override
  ConditionFlags flagsFor(ConditionFormState state) => flags;

  @override
  bool accepts(Condition condition) => condition is AtAreaEdgeCondition;

  @override
  ConditionFormState readFrom(Condition condition) => switch (condition) {
    AtAreaEdgeCondition(:final isUnique, :final isNegated) =>
      ConditionFormState(isUnique: isUnique, isNegated: isNegated),
    _ => const ConditionFormState(),
  };

  @override
  Condition? build(ConditionFormState state, ConditionFormContext context) =>
      AtAreaEdgeCondition(isUnique: state.isUnique, isNegated: state.isNegated);
}
