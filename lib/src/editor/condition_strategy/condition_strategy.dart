import '../../domain/index.dart';
import 'condition_field.dart';
import 'condition_flags.dart';
import 'condition_form_context.dart';
import 'condition_form_state.dart';
import 'condition_toggle.dart';

/// Defines one selectable entry in the clue editor's condition dropdown.
abstract interface class ConditionStrategy {
  /// The label shown in the "Bedingung" dropdown.
  String get label;

  /// The segmented toggles shown for this strategy given [state].
  List<ConditionToggle> togglesFor(ConditionFormState state);

  /// The input fields shown for the active variant in [state].
  List<ConditionField> fieldsFor(
    ConditionFormState state,
    ConditionFormContext context,
  );

  /// Modifier switch capabilities for the active variant in [state].
  ConditionFlags flagsFor(ConditionFormState state);

  /// Whether this strategy handles [condition] when editing an existing clue.
  bool accepts(Condition condition);

  /// Extracts the initial [ConditionFormState] from [condition], for which
  /// [accepts] returned `true`.
  ConditionFormState readFrom(Condition condition);

  /// Builds the [Condition] from [state] and [context], or returns `null` when
  /// required inputs are still missing.
  Condition? build(ConditionFormState state, ConditionFormContext context);
}
