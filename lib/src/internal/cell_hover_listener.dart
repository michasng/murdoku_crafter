import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'hover_position_listener.dart';
import 'locate_cell.dart';

/// Reports the cell a hovering pointer (mouse or pen) is over while no
/// pointer button is pressed and no pan-zoom runs: `null` when the pointer
/// leaves the grid, presses a button or pans or zooms the content. Touch
/// pointers never hover, so they never report a cell.
class CellHoverListener extends StatefulWidget {
  /// Creates a listener over a grid of [columnCount] by [rowCount] square
  /// cells of [cellSizePixels] that reports to [onHoveredCell].
  const CellHoverListener({
    super.key,
    required this.columnCount,
    required this.rowCount,
    required this.cellSizePixels,
    required this.onHoveredCell,
  });

  /// The number of columns of the grid.
  final int columnCount;

  /// The number of rows of the grid.
  final int rowCount;

  /// The width and height of one cell.
  final double cellSizePixels;

  /// Called with the hovered cell whenever it changes, and with `null`
  /// when the pointer stops hovering the grid.
  final ValueChanged<CellPosition?> onHoveredCell;

  @override
  State<CellHoverListener> createState() => _CellHoverListenerState();
}

class _CellHoverListenerState extends State<CellHoverListener> {
  CellPosition? _reportedCell;

  void _handleHoverPositionChanged(Offset? localPosition) {
    final cell = localPosition == null
        ? null
        : locateCell(
            localPosition,
            columnCount: widget.columnCount,
            rowCount: widget.rowCount,
            cellSizePixels: widget.cellSizePixels,
          );
    if (cell == _reportedCell) return;
    _reportedCell = cell;
    widget.onHoveredCell(cell);
  }

  @override
  Widget build(BuildContext context) => HoverPositionListener(
    onHoverPositionChanged: _handleHoverPositionChanged,
  );
}
