import '../../domain/index.dart';
import '../../editor/condition_strategy/index.dart';

/// Strategy for area-membership conditions.
final class InAreaConditionStrategy implements ConditionStrategy {
  /// Creates the strategy with labels, selection mode, and flags configured in
  /// the central registry.
  const InAreaConditionStrategy({
    required this.label,
    required this.areasLabel,
    required this.selectionMode,
    required this.flags,
  });

  @override
  final String label;

  /// Label for the area multi-select field.
  final String areasLabel;

  /// Multi-select semantics for areas.
  final MultiSelectMode selectionMode;

  /// Modifier flags for this condition.
  final ConditionFlags flags;

  @override
  List<ConditionToggle> togglesFor(ConditionFormState state) => const [];

  @override
  List<ConditionField> fieldsFor(
    ConditionFormState state,
    ConditionFormContext context,
  ) => [AreasField(label: areasLabel, selectionMode: selectionMode)];

  @override
  ConditionFlags flagsFor(ConditionFormState state) => flags;

  @override
  bool accepts(Condition condition) => condition is InAreaCondition;

  @override
  ConditionFormState readFrom(Condition condition) => switch (condition) {
    InAreaCondition(:final areas, :final isUnique, :final isNegated) =>
      ConditionFormState(
        areaIds: {for (final area in areas) area.id},
        isUnique: isUnique,
        isNegated: isNegated,
      ),
    _ => const ConditionFormState(),
  };

  @override
  Condition? build(ConditionFormState state, ConditionFormContext context) {
    final areas = {
      for (final area in context.areaDefinitions)
        if (state.areaIds.contains(area.id)) AreaReference.of(area),
    };
    if (areas.isEmpty) return null;
    return InAreaCondition(
      areas: areas,
      isUnique: state.isUnique,
      isNegated: state.isNegated,
    );
  }
}
