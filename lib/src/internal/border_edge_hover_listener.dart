import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'hover_position_listener.dart';
import 'locate_border_edge.dart';
import 'locate_cell.dart';

class BorderEdgeHoverListener extends StatefulWidget {
  const BorderEdgeHoverListener({
    super.key,
    required this.puzzle,
    required this.cellSizePixels,
    required this.gridOriginOffset,
    required this.onHoveredBorderEdge,
    this.onlyOccupied = false,
    this.onHoveredCell,
  });

  final Puzzle puzzle;

  final double cellSizePixels;

  final Offset gridOriginOffset;

  final ValueChanged<BorderEdge?> onHoveredBorderEdge;

  final bool onlyOccupied;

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
