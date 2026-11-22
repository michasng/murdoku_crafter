import '../../domain/index.dart';

/// Whether a line of the map is a row or a column.
enum LineAxis {
  /// Horizontal lines.
  row(germanSingular: 'Zeile', germanPlural: 'Zeilen'),

  /// Vertical lines.
  column(germanSingular: 'Spalte', germanPlural: 'Spalten');

  const LineAxis({required this.germanSingular, required this.germanPlural});

  /// The German name of one line, e.g. "Zeile".
  final String germanSingular;

  /// The German name of several lines, e.g. "Zeilen".
  final String germanPlural;

  /// The index of the line along this axis that [cell] lies on.
  int indexOf(CellPosition cell) => switch (this) {
    LineAxis.row => cell.row,
    LineAxis.column => cell.column,
  };
}
