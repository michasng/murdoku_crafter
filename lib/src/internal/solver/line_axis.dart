import '../../domain/index.dart';

enum LineAxis {
  row(germanSingular: 'Zeile', germanPlural: 'Zeilen'),

  column(germanSingular: 'Spalte', germanPlural: 'Spalten');

  const LineAxis({required this.germanSingular, required this.germanPlural});

  final String germanSingular;

  final String germanPlural;

  int indexOf(CellPosition cell) => switch (this) {
    LineAxis.row => cell.row,
    LineAxis.column => cell.column,
  };
}
