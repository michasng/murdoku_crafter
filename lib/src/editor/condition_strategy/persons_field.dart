part of 'condition_field.dart';

/// Multi-select chip field for person references, including "Verdächtiger".
final class PersonsField extends ConditionField {
  /// Creates a person multi-select field.
  const PersonsField({super.label = 'Personen', required this.selectionMode});

  /// Whether all chosen persons or any one of them must hold.
  final MultiSelectMode selectionMode;
}
