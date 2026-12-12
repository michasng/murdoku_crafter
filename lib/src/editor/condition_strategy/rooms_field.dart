part of 'condition_field.dart';

/// Multi-select chip field for map rooms.
final class RoomsField extends ConditionField {
  /// Creates a room multi-select field.
  const RoomsField({super.label = 'Räume', required this.selectionMode});

  /// Whether all chosen rooms or any one of them must hold.
  final MultiSelectMode selectionMode;
}
