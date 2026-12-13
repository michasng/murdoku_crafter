part of 'condition_field.dart';

final class ObjectsField extends ConditionField {
  const ObjectsField({
    super.label = 'Objekte',
    required this.selectionMode,
    this.filter = ObjectTypeFilter.all,
  });

  final MultiSelectMode selectionMode;

  final ObjectTypeFilter filter;
}
