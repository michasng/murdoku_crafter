import 'multi_select_mode.dart';
import 'object_type_filter.dart';

part 'rooms_field.dart';
part 'directions_field.dart';
part 'line_number_field.dart';
part 'object_field.dart';
part 'objects_field.dart';
part 'other_person_count_field.dart';
part 'person_field.dart';
part 'persons_field.dart';

/// An input field displayed by the condition form for a strategy variant.
sealed class ConditionField {
  /// Creates a field with [label].
  const ConditionField({required this.label});

  /// The label shown above the input.
  final String label;
}
