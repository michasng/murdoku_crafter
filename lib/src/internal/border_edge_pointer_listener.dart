import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../view/index.dart';
import 'cell_stroke_tracker.dart';
import 'locate_border_edge.dart';
import 'primary_pointer_listener.dart';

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
  final _strokeTracker = CellStrokeTracker();
  var _isCellStroke = false;

  void _startStroke(Offset localPosition) {
    final gridPosition = localPosition - widget.gridOriginOffset;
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
    final onCellPointed = widget.onCellPointed;
    if (onCellPointed == null) return;
    _isCellStroke = true;
    _strokeTracker.start(
      gridPosition,
      columnCount: widget.puzzle.columnCount,
      rowCount: widget.puzzle.rowCount,
      cellSizePixels: widget.cellSizePixels,
      onCellPointed: onCellPointed,
    );
  }

  void _updateStroke(Offset localPosition) {
    if (!_isCellStroke || !widget.allowsCellDrag) return;
    final onCellPointed = widget.onCellPointed;
    if (onCellPointed == null) return;
    _strokeTracker.update(
      localPosition - widget.gridOriginOffset,
      columnCount: widget.puzzle.columnCount,
      rowCount: widget.puzzle.rowCount,
      cellSizePixels: widget.cellSizePixels,
      onCellPointed: onCellPointed,
    );
  }

  void _endStroke() {
    _isCellStroke = false;
    _strokeTracker.reset();
  }

  @override
  Widget build(BuildContext context) => PrimaryPointerListener(
    onStrokeStart: _startStroke,
    onStrokeUpdate: _updateStroke,
    onStrokeEnd: _endStroke,
  );
}
