import '../../domain/index.dart';
import '../../editor/condition_strategy/index.dart';

/// Strategy for standing in a corner.
final class InCornerConditionStrategy implements ConditionStrategy {
  /// Creates the strategy with [label] and [flags] configured in the central
  /// registry.
  const InCornerConditionStrategy({required this.label, required this.flags});

  @override
  final String label;

  /// Modifier flags for this condition.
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
  bool accepts(Condition condition) => condition is InCornerCondition;

  @override
  ConditionFormState readFrom(Condition condition) => switch (condition) {
    InCornerCondition(:final isUnique, :final isNegated) => ConditionFormState(
      isUnique: isUnique,
      isNegated: isNegated,
    ),
    _ => const ConditionFormState(),
  };

  @override
  Condition? build(ConditionFormState state, ConditionFormContext context) =>
      InCornerCondition(isUnique: state.isUnique, isNegated: state.isNegated);
}
