import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'locate_cell.dart';

const _samplesPerCell = 4;

/// Reports each cell of a grid that a pressed pointer (mouse, touch or pen)
/// enters, once per cell in a row, while tapping or dragging over its space;
/// cells passed between two pointer events are reported too.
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
  Offset? _lastPointerPosition;

  void _press(Offset localPosition) {
    _lastPointerPosition = localPosition;
    _pointAt(localPosition);
  }

  void _drag(Offset localPosition) {
    final start = _lastPointerPosition ?? localPosition;
    _lastPointerPosition = localPosition;
    final movement = localPosition - start;
    final sampleCount =
        (movement.distance / widget.cellSizePixels * _samplesPerCell).ceil();
    for (var sample = 1; sample <= sampleCount; sample++) {
      _pointAt(start + movement * (sample / sampleCount));
    }
  }

  void _pointAt(Offset localPosition) {
    final cell = locateCell(
      localPosition,
      columnCount: widget.columnCount,
      rowCount: widget.rowCount,
      cellSizePixels: widget.cellSizePixels,
    );
    if (cell == _lastPointedCell) return;
    _lastPointedCell = cell;
    if (cell != null) widget.onCellPointed(cell);
  }

  void _release() {
    _lastPointedCell = null;
    _lastPointerPosition = null;
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: (event) => _press(event.localPosition),
    onPointerMove: (event) => _drag(event.localPosition),
    onPointerUp: (_) => _release(),
    onPointerCancel: (_) => _release(),
    child: const SizedBox.expand(),
  );
}
