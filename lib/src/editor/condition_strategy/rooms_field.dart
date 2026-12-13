part of 'condition_field.dart';

final class RoomsField extends ConditionField {
  const RoomsField({super.label = 'Räume', required this.selectionMode});

  final MultiSelectMode selectionMode;
}
