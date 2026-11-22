import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'locate_cell.dart';

/// Reports cells of a grid that are tapped, and cells that are held by a
/// long press or a secondary click.
class CellGestureDetector extends StatelessWidget {
  /// Creates a detector over a grid of [columnCount] by [rowCount] square
  /// cells of [cellSizePixels].
  const CellGestureDetector({
    super.key,
    required this.columnCount,
    required this.rowCount,
    required this.cellSizePixels,
    this.onCellTapped,
    this.onCellHeld,
  });

  /// The number of columns of the grid.
  final int columnCount;

  /// The number of rows of the grid.
  final int rowCount;

  /// The width and height of one cell.
  final double cellSizePixels;

  /// Called with each tapped cell, if given.
  final ValueChanged<CellPosition>? onCellTapped;

  /// Called with each cell long pressed or clicked secondarily, if given.
  final ValueChanged<CellPosition>? onCellHeld;

  void _report(Offset localPosition, ValueChanged<CellPosition>? callback) {
    if (callback == null) return;
    final cell = locateCell(
      localPosition,
      columnCount: columnCount,
      rowCount: rowCount,
      cellSizePixels: cellSizePixels,
    );
    if (cell != null) callback(cell);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapUp: (details) => _report(details.localPosition, onCellTapped),
    onLongPressStart: (details) => _report(details.localPosition, onCellHeld),
    onSecondaryTapUp: (details) => _report(details.localPosition, onCellHeld),
    child: const SizedBox.expand(),
  );
}
