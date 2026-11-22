import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

/// Reports each cell of a grid that a pressed pointer (mouse, touch or pen)
/// enters, once per cell in a row, while tapping or dragging over its space.
class CellPointerListener extends StatefulWidget {
  /// Creates a listener over a grid of [columnCount] by [rowCount] square
  /// cells of [cellSizePixels] that reports to [onCellPointed].
  const CellPointerListener({
    super.key,
    required this.columnCount,
    required this.rowCount,
    required this.cellSizePixels,
    required this.onCellPointed,
  });

  /// The number of columns of the grid.
  final int columnCount;

  /// The number of rows of the grid.
  final int rowCount;

  /// The width and height of one cell.
  final double cellSizePixels;

  /// Called with each cell the pointer enters.
  final ValueChanged<CellPosition> onCellPointed;

  @override
  State<CellPointerListener> createState() => _CellPointerListenerState();
}

class _CellPointerListenerState extends State<CellPointerListener> {
  CellPosition? _lastPointedCell;

  void _pointAt(Offset localPosition) {
    final column = (localPosition.dx / widget.cellSizePixels).floor();
    final row = (localPosition.dy / widget.cellSizePixels).floor();
    final isInside =
        column >= 0 &&
        column < widget.columnCount &&
        row >= 0 &&
        row < widget.rowCount;
    final cell = isInside ? CellPosition(column: column, row: row) : null;
    if (cell == _lastPointedCell) return;
    _lastPointedCell = cell;
    if (cell != null) widget.onCellPointed(cell);
  }

  void _release() => _lastPointedCell = null;

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: (event) => _pointAt(event.localPosition),
    onPointerMove: (event) => _pointAt(event.localPosition),
    onPointerUp: (_) => _release(),
    onPointerCancel: (_) => _release(),
    child: const SizedBox.expand(),
  );
}
