part of 'condition_field.dart';

final class LineNumberField extends ConditionField {
  const LineNumberField({super.label = 'Nummer', required this.lineCount});

  final int lineCount;
}
