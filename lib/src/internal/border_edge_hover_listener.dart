import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'hover_position_listener.dart';
import 'locate_border_edge.dart';
import 'locate_cell.dart';

/// Reports the nearest matching wall edge on [puzzle] that a hovering pointer
/// (mouse or pen) is near while no pointer button is pressed and no pan-zoom
/// runs, falling back to [onHoveredCell] when no border edge is hit. Reports
/// `null` when away from targets, when the pointer leaves, presses a button,
/// or pans or zooms the content.
class BorderEdgeHoverListener extends StatefulWidget {
  /// Creates a hover listener over [puzzle] with cells of [cellSizePixels],
  /// whose grid top-left sits at [gridOriginOffset] inside this widget's local
  /// coordinates.
  const BorderEdgeHoverListener({
    super.key,
    required this.puzzle,
    required this.cellSizePixels,
    required this.gridOriginOffset,
    required this.onHoveredBorderEdge,
    this.onlyOccupied = false,
    this.onHoveredCell,
  });

  /// The puzzle whose wall edges and cells are hit-tested.
  final Puzzle puzzle;

  /// The width and height of one cell.
  final double cellSizePixels;

  /// The offset of cell `(0, 0)`'s top-left corner in this widget's local
  /// coordinate space.
  final Offset gridOriginOffset;

  /// Called with the hovered wall edge whenever it changes, and with `null`
  /// when the pointer stops hovering a matching wall edge.
  final ValueChanged<BorderEdge?> onHoveredBorderEdge;

  /// Whether only edges holding a border object are matched (using the narrow
  /// eraser hit zone).
  final bool onlyOccupied;

  /// Optional cell hover callback used whenever no matching border edge is
  /// hit.
  final ValueChanged<CellPosition?>? onHoveredCell;

  @override
  State<BorderEdgeHoverListener> createState() =>
      _BorderEdgeHoverListenerState();
}

class _BorderEdgeHoverListenerState extends State<BorderEdgeHoverListener> {
  BorderEdge? _reportedEdge;
  CellPosition? _reportedCell;

  void _handleHoverPositionChanged(Offset? localPosition) {
    if (localPosition == null) {
      _report(edge: null, cell: null);
      return;
    }
    final gridPosition = localPosition - widget.gridOriginOffset;
    final edge = locateBorderEdge(
      gridPosition,
      puzzle: widget.puzzle,
      cellSizePixels: widget.cellSizePixels,
      onlyOccupied: widget.onlyOccupied,
    );
    if (edge != null) {
      _report(edge: edge, cell: null);
      return;
    }
    final cell = widget.onHoveredCell == null
        ? null
        : locateCell(
            gridPosition,
            columnCount: widget.puzzle.columnCount,
            rowCount: widget.puzzle.rowCount,
            cellSizePixels: widget.cellSizePixels,
          );
    _report(edge: null, cell: cell);
  }

  void _report({required BorderEdge? edge, required CellPosition? cell}) {
    if (edge != _reportedEdge) {
      _reportedEdge = edge;
      widget.onHoveredBorderEdge(edge);
    }
    if (cell != _reportedCell) {
      _reportedCell = cell;
      widget.onHoveredCell?.call(cell);
    }
  }

  @override
  Widget build(BuildContext context) => HoverPositionListener(
    onHoverPositionChanged: _handleHoverPositionChanged,
  );
}
