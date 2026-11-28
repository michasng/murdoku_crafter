part of 'condition_field.dart';

/// Single-select dropdown field for a 1-based row or column number.
final class LineNumberField extends ConditionField {
  /// Creates a line number field with [lineCount] available lines.
  const LineNumberField({super.label = 'Nummer', required this.lineCount});

  /// Total number of rows or columns offered.
  final int lineCount;
}
