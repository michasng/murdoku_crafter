part of 'condition_field.dart';

/// Multi-select chip field for object types.
final class ObjectsField extends ConditionField {
  /// Creates an object multi-select field.
  const ObjectsField({
    super.label = 'Objekte',
    required this.selectionMode,
    this.filter = ObjectTypeFilter.all,
  });

  /// Whether all chosen objects or any one of them must hold.
  final MultiSelectMode selectionMode;

  /// Which object types are offered by this field.
  final ObjectTypeFilter filter;
}
