import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';

/// Hand-written fake [ConditionStrategy] for testing [ClueDialog] without
/// coupling tests to the concrete registry configuration.
final class FakeConditionStrategy implements ConditionStrategy {
  /// Creates a configurable fake strategy.
  const FakeConditionStrategy({
    required this.label,
    this.toggles,
    this.fields,
    this.flags,
    this.acceptsCondition,
    this.readCondition,
    required this.buildCondition,
  });

  @override
  final String label;

  /// Returns toggles for the current form state; defaults to none.
  final List<ConditionToggle> Function(ConditionFormState state)? toggles;

  /// Returns fields for the current form state; defaults to none.
  final List<ConditionField> Function(
    ConditionFormState state,
    ConditionFormContext context,
  )?
  fields;

  /// Returns flags for the current form state; defaults to all false.
  final ConditionFlags Function(ConditionFormState state)? flags;

  /// Predicate deciding whether this strategy accepts an existing condition.
  final bool Function(Condition condition)? acceptsCondition;

  /// Reads an existing condition into form state.
  final ConditionFormState Function(Condition condition)? readCondition;

  /// Builds a condition from the current form state.
  final Condition? Function(
    ConditionFormState state,
    ConditionFormContext context,
  )
  buildCondition;

  @override
  List<ConditionToggle> togglesFor(ConditionFormState state) =>
      toggles?.call(state) ?? const [];

  @override
  List<ConditionField> fieldsFor(
    ConditionFormState state,
    ConditionFormContext context,
  ) => fields?.call(state, context) ?? const [];

  @override
  ConditionFlags flagsFor(ConditionFormState state) =>
      flags?.call(state) ?? const ConditionFlags();

  @override
  bool accepts(Condition condition) =>
      acceptsCondition?.call(condition) ?? false;

  @override
  ConditionFormState readFrom(Condition condition) =>
      readCondition?.call(condition) ?? const ConditionFormState();

  @override
  Condition? build(ConditionFormState state, ConditionFormContext context) =>
      buildCondition(state, context);
}
