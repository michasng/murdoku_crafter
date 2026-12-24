part of 'condition_field.dart';

final class AreasField extends ConditionField {
  const AreasField({super.label = 'Räume', required this.selectionMode});

  final MultiSelectMode selectionMode;
}
