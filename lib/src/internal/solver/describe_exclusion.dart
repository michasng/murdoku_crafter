import '../../domain/index.dart';
import 'format_cell_position.dart';

/// The German text for ruling out [excludedCells] for the character called
/// [name], who keeps [remainingCells], e.g. "Anton: nur Feld (3,4) möglich".
String describeExclusion(
  String name,
  Set<CellPosition> excludedCells,
  Set<CellPosition> remainingCells,
) {
  if (remainingCells.length == 1) {
    return '$name: nur Feld ${formatCellPosition(remainingCells.single)} '
        'möglich';
  }
  final cellsText = excludedCells.map(formatCellPosition).join(', ');
  if (excludedCells.length == 1) {
    return '$name: Feld $cellsText ausgeschlossen';
  }
  return '$name: Felder $cellsText ausgeschlossen';
}
