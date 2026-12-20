import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'cell_stroke_tracker.dart';
import 'locate_border_edge.dart';
import 'primary_pointer_listener.dart';

class BorderEdgePointerListener extends StatefulWidget {
  const BorderEdgePointerListener({
    super.key,
    required this.puzzle,
    required this.cellSizePixels,
    required this.gridOriginOffset,
    required this.onBorderEdgePointed,
    this.onlyOccupied = false,
    this.onCellPointed,
    this.onCellStrokeEnd,
    this.allowsCellDrag = true,
  });

  final Puzzle puzzle;

  final double cellSizePixels;

  final Offset gridOriginOffset;

  final ValueChanged<BorderEdge> onBorderEdgePointed;

  final bool onlyOccupied;

  final ValueChanged<CellPosition>? onCellPointed;

  final VoidCallback? onCellStrokeEnd;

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
    if (_isCellStroke) widget.onCellStrokeEnd?.call();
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
