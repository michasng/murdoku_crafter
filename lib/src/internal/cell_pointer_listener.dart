import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../view/index.dart';
import 'locate_cell.dart';

const _samplesPerCell = 4;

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
  CellPosition? _lastPointedCell;
  Offset? _lastPointerPosition;
  var _pressedPointerCount = 0;
  var _isViewTransforming = false;
  ViewTransformScope? _viewTransformScope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = ViewTransformScope.maybeOf(context);
    if (identical(scope, _viewTransformScope)) return;
    _viewTransformScope?.isTransforming.removeListener(
      _handleViewTransformChanged,
    );
    _viewTransformScope = scope;
    scope?.isTransforming.addListener(_handleViewTransformChanged);
    _handleViewTransformChanged();
  }

  @override
  void dispose() {
    _viewTransformScope?.isTransforming.removeListener(
      _handleViewTransformChanged,
    );
    super.dispose();
  }

  void _handleViewTransformChanged() {
    final wasViewTransforming = _isViewTransforming;
    _isViewTransforming = _viewTransformScope?.isTransforming.value ?? false;
    if (_isViewTransforming && !wasViewTransforming) _stopReporting();
  }

  void _press(PointerDownEvent event) {
    _pressedPointerCount++;
    if (_pressedPointerCount > 1 || _isViewTransforming) {
      _stopReporting();
      return;
    }
    if (event.buttons != kPrimaryButton) return;
    _startStrokeAt(event.localPosition);
  }

  void _drag(PointerMoveEvent event) {
    if (!widget.allowsDrag) return;
    if (_pressedPointerCount > 1 || _isViewTransforming) return;
    if (event.buttons != kPrimaryButton) return;
    _continueStrokeAt(event.localPosition);
  }

  void _release(PointerEvent event) {
    if (_pressedPointerCount > 0) _pressedPointerCount--;
    _stopReporting();
  }

  void _startStrokeAt(Offset localPosition) {
    _lastPointerPosition = localPosition;
    _pointAt(localPosition);
  }

  void _continueStrokeAt(Offset localPosition) {
    final start = _lastPointerPosition ?? localPosition;
    _lastPointerPosition = localPosition;
    final movement = localPosition - start;
    final sampleCount =
        (movement.distance / widget.cellSizePixels * _samplesPerCell).ceil();
    for (var sample = 1; sample <= sampleCount; sample++) {
      _pointAt(start + movement * (sample / sampleCount));
    }
  }

  void _stopReporting() {
    _lastPointedCell = null;
    _lastPointerPosition = null;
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

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: _press,
    onPointerMove: _drag,
    onPointerUp: _release,
    onPointerCancel: _release,
    child: const SizedBox.expand(),
  );
}
