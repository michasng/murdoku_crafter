import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';

// Avoids coupling dialog tests to the concrete registry configuration.
final class FakeConditionStrategy implements ConditionStrategy {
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

  final List<ConditionToggle> Function(ConditionFormState state)? toggles;

  final List<ConditionField> Function(
    ConditionFormState state,
    ConditionFormContext context,
  )?
  fields;

  final ConditionFlags Function(ConditionFormState state)? flags;

  final bool Function(Condition condition)? acceptsCondition;

  final ConditionFormState Function(Condition condition)? readCondition;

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
