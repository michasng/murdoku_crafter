import '../../domain/index.dart';

/// The one-based "(column,row)" text of [position], e.g. "(3,4)".
String formatCellPosition(CellPosition position) =>
    '(${position.column + 1},${position.row + 1})';
