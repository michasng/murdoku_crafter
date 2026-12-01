import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../view/index.dart';
import 'locate_border_edge.dart';
import 'locate_cell.dart';

const _samplesPerCell = 4;

/// Reports the nearest matching wall edge on [puzzle] when a single primary
/// pointer (mouse, touch or pen) presses down within the edge hit zone, or
/// falls back to reporting cells to [onCellPointed] when no matching edge is
/// hit. Edge clicks never drag-paint; cell strokes drag when [allowsCellDrag]
/// is `true`. A second pointer and a view transform gesture reported by a
/// surrounding [ViewTransformScope] suppress reporting until every pointer is
/// up again.
class BorderEdgePointerListener extends StatefulWidget {
  /// Creates a border-edge pointer listener over [puzzle] with cells of
  /// [cellSizePixels], whose grid top-left sits at [gridOriginOffset] inside
  /// this widget's local coordinates.
  const BorderEdgePointerListener({
    super.key,
    required this.puzzle,
    required this.cellSizePixels,
    required this.gridOriginOffset,
    required this.onBorderEdgePointed,
    this.onlyOccupied = false,
    this.onCellPointed,
    this.allowsCellDrag = true,
  });

  /// The puzzle whose wall edges and cells are hit-tested.
  final Puzzle puzzle;

  /// The width and height of one cell.
  final double cellSizePixels;

  /// The offset of cell `(0, 0)`'s top-left corner in this widget's local
  /// coordinate space.
  final Offset gridOriginOffset;

  /// Called with the wall edge clicked by the primary pointer.
  final ValueChanged<BorderEdge> onBorderEdgePointed;

  /// Whether only edges holding a border object are matched (using the narrow
  /// eraser hit zone).
  final bool onlyOccupied;

  /// Optional cell callback used when pointer-down misses every matching
  /// border edge.
  final ValueChanged<CellPosition>? onCellPointed;

  /// Whether dragging a fallback cell stroke continues reporting entered
  /// cells to [onCellPointed].
  final bool allowsCellDrag;

  @override
  State<BorderEdgePointerListener> createState() =>
      _BorderEdgePointerListenerState();
}

class _BorderEdgePointerListenerState extends State<BorderEdgePointerListener> {
  var _pressedPointerCount = 0;
  var _isViewTransforming = false;
  var _isCellStroke = false;
  CellPosition? _lastPointedCell;
  Offset? _lastGridPosition;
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
    if (_isViewTransforming && !wasViewTransforming) _stopCellStroke();
  }

  void _press(PointerDownEvent event) {
    _pressedPointerCount++;
    if (_pressedPointerCount > 1 || _isViewTransforming) {
      _stopCellStroke();
      return;
    }
    if (event.buttons != kPrimaryButton) return;
    final gridPosition = event.localPosition - widget.gridOriginOffset;
    final edge = locateBorderEdge(
      gridPosition,
      puzzle: widget.puzzle,
      cellSizePixels: widget.cellSizePixels,
      onlyOccupied: widget.onlyOccupied,
    );
    if (edge != null) {
      widget.onBorderEdgePointed(edge);
      return;
    }
    if (widget.onCellPointed != null) _startCellStrokeAt(gridPosition);
  }

  void _drag(PointerMoveEvent event) {
    if (!_isCellStroke || !widget.allowsCellDrag) return;
    if (_pressedPointerCount > 1 || _isViewTransforming) return;
    if (event.buttons != kPrimaryButton) return;
    _continueCellStrokeAt(event.localPosition - widget.gridOriginOffset);
  }

  void _release(PointerEvent event) {
    if (_pressedPointerCount > 0) _pressedPointerCount--;
    _stopCellStroke();
  }

  void _startCellStrokeAt(Offset gridPosition) {
    _isCellStroke = true;
    _lastGridPosition = gridPosition;
    _pointCellAt(gridPosition);
  }

  void _continueCellStrokeAt(Offset gridPosition) {
    final start = _lastGridPosition ?? gridPosition;
    _lastGridPosition = gridPosition;
    final movement = gridPosition - start;
    final sampleCount =
        (movement.distance / widget.cellSizePixels * _samplesPerCell).ceil();
    for (var sample = 1; sample <= sampleCount; sample++) {
      _pointCellAt(start + movement * (sample / sampleCount));
    }
  }

  void _stopCellStroke() {
    _isCellStroke = false;
    _lastPointedCell = null;
    _lastGridPosition = null;
  }

  void _pointCellAt(Offset gridPosition) {
    final cell = locateCell(
      gridPosition,
      columnCount: widget.puzzle.columnCount,
      rowCount: widget.puzzle.rowCount,
      cellSizePixels: widget.cellSizePixels,
    );
    if (cell == _lastPointedCell) return;
    _lastPointedCell = cell;
    if (cell != null) widget.onCellPointed?.call(cell);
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
