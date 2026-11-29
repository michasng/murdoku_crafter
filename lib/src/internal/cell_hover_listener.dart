import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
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
  var _pressedPointerCount = 0;
  var _isPanZooming = false;

  void _hover(PointerHoverEvent event) {
    if (_pressedPointerCount > 0 || _isPanZooming) return;
    _reportCellAt(event.localPosition);
  }

  void _press(PointerDownEvent event) {
    _pressedPointerCount++;
    _report(null);
  }

  void _release(PointerUpEvent event) {
    if (_pressedPointerCount > 0) _pressedPointerCount--;
    if (_pressedPointerCount > 0 || event.kind != PointerDeviceKind.mouse) {
      return;
    }
    _reportCellAt(event.localPosition);
  }

  void _cancel(PointerCancelEvent event) {
    if (_pressedPointerCount > 0) _pressedPointerCount--;
  }

  void _startPanZoom(PointerPanZoomStartEvent event) {
    _isPanZooming = true;
    _report(null);
  }

  void _endPanZoom(PointerPanZoomEndEvent event) => _isPanZooming = false;

  void _reportCellAt(Offset localPosition) => _report(
    locateCell(
      localPosition,
      columnCount: widget.columnCount,
      rowCount: widget.rowCount,
      cellSizePixels: widget.cellSizePixels,
    ),
  );

  void _report(CellPosition? cell) {
    if (cell == _reportedCell) return;
    _reportedCell = cell;
    widget.onHoveredCell(cell);
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    opaque: false,
    onHover: _hover,
    onExit: (_) => _report(null),
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _press,
      onPointerUp: _release,
      onPointerCancel: _cancel,
      onPointerPanZoomStart: _startPanZoom,
      onPointerPanZoomEnd: _endPanZoom,
      child: const SizedBox.expand(),
    ),
  );
}
