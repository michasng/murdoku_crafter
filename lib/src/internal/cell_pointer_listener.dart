import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../view/index.dart';
import 'cell_stroke_tracker.dart';
import 'primary_pointer_listener.dart';

/// Reports each cell of a grid that a pressed primary pointer (mouse,
/// touch or pen) enters, once per cell in a row, while tapping or
/// dragging over its space; cells passed between two pointer events are
/// reported too. A second pointer and a view transform gesture reported
/// by a surrounding [ViewTransformScope] cancel the running report until
/// every pointer is up again.
class CellPointerListener extends StatefulWidget {
  /// Creates a listener over a grid of [columnCount] by [rowCount] square
  /// cells of [cellSizePixels] that reports to [onCellPointed].
  const CellPointerListener({
    super.key,
    required this.columnCount,
    required this.rowCount,
    required this.cellSizePixels,
    required this.onCellPointed,
    this.allowsDrag = true,
  });

  /// The number of columns of the grid.
  final int columnCount;

  /// The number of rows of the grid.
  final int rowCount;

  /// The width and height of one cell.
  final double cellSizePixels;

  /// Called with each cell the pointer enters.
  final ValueChanged<CellPosition> onCellPointed;

  /// Whether dragging a pressed pointer across cells reports newly entered
  /// cells; when `false`, only pointer-down is reported.
  final bool allowsDrag;

  @override
  State<CellPointerListener> createState() => _CellPointerListenerState();
}

class _CellPointerListenerState extends State<CellPointerListener> {
  final _strokeTracker = CellStrokeTracker();

  void _startStroke(Offset localPosition) => _strokeTracker.start(
    localPosition,
    columnCount: widget.columnCount,
    rowCount: widget.rowCount,
    cellSizePixels: widget.cellSizePixels,
    onCellPointed: widget.onCellPointed,
  );

  void _updateStroke(Offset localPosition) {
    if (!widget.allowsDrag) return;
    _strokeTracker.update(
      localPosition,
      columnCount: widget.columnCount,
      rowCount: widget.rowCount,
      cellSizePixels: widget.cellSizePixels,
      onCellPointed: widget.onCellPointed,
    );
  }

  @override
  Widget build(BuildContext context) => PrimaryPointerListener(
    onStrokeStart: _startStroke,
    onStrokeUpdate: _updateStroke,
    onStrokeEnd: _strokeTracker.reset,
  );
}
