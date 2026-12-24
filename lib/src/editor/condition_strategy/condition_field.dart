import 'multi_select_mode.dart';
import 'object_type_filter.dart';

part 'areas_field.dart';
part 'directions_field.dart';
part 'line_number_field.dart';
part 'object_field.dart';
part 'objects_field.dart';
part 'other_person_count_field.dart';
part 'person_field.dart';
part 'persons_field.dart';

sealed class ConditionField {
  const ConditionField({required this.label});

  final String label;
}
