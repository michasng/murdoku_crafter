part of 'condition_field.dart';

/// Multi-select chip field for map areas.
final class AreasField extends ConditionField {
  /// Creates an area multi-select field.
  const AreasField({super.label = 'Bereiche', required this.selectionMode});

  /// Whether all chosen areas or any one of them must hold.
  final MultiSelectMode selectionMode;
}
