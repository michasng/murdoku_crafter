import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'hover_position_listener.dart';
import 'locate_cell.dart';
import 'locate_cell_edge.dart';

class CellEdgeHoverListener extends StatefulWidget {
  const CellEdgeHoverListener({
    super.key,
    required this.puzzle,
    required this.cellSizePixels,
    required this.gridOriginOffset,
    required this.onHoveredCellEdge,
    this.restrictedToOccupied = false,
    this.onHoveredCell,
  });

  final Puzzle puzzle;

  final double cellSizePixels;

  final Offset gridOriginOffset;

  final ValueChanged<CellEdge?> onHoveredCellEdge;

  final bool restrictedToOccupied;

  final ValueChanged<CellPosition?>? onHoveredCell;

  @override
  State<CellEdgeHoverListener> createState() => _CellEdgeHoverListenerState();
}

class _CellEdgeHoverListenerState extends State<CellEdgeHoverListener> {
  CellEdge? _reportedEdge;
  CellPosition? _reportedCell;

  void _handleHoverPositionChanged(Offset? localPosition) {
    if (localPosition == null) {
      _report(edge: null, cell: null);
      return;
    }
    final gridPosition = localPosition - widget.gridOriginOffset;
    final edge = locateCellEdge(
      gridPosition,
      puzzle: widget.puzzle,
      cellSizePixels: widget.cellSizePixels,
      restrictedToOccupied: widget.restrictedToOccupied,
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

  void _report({required CellEdge? edge, required CellPosition? cell}) {
    if (edge != _reportedEdge) {
      _reportedEdge = edge;
      widget.onHoveredCellEdge(edge);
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
