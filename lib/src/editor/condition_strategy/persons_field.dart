part of 'condition_field.dart';

final class PersonsField extends ConditionField {
  const PersonsField({super.label = 'Personen', required this.selectionMode});

  final MultiSelectMode selectionMode;
}
