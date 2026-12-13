import '../../domain/index.dart';
import 'condition_field.dart';
import 'condition_flags.dart';
import 'condition_form_context.dart';
import 'condition_form_state.dart';
import 'condition_toggle.dart';

abstract interface class ConditionStrategy {
  String get label;

  List<ConditionToggle> togglesFor(ConditionFormState state);

  List<ConditionField> fieldsFor(
    ConditionFormState state,
    ConditionFormContext context,
  );

  ConditionFlags flagsFor(ConditionFormState state);

  bool accepts(Condition condition);

  // Only called for conditions this strategy accepts.
  ConditionFormState readFrom(Condition condition);

  Condition? build(ConditionFormState state, ConditionFormContext context);
}
