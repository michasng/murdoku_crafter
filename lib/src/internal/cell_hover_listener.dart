import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'hover_position_listener.dart';
import 'locate_cell.dart';

class CellHoverListener extends StatefulWidget {
  const CellHoverListener({
    super.key,
    required this.columnCount,
    required this.rowCount,
    required this.cellSizePixels,
    required this.onHoveredCell,
  });

  final int columnCount;

  final int rowCount;

  final double cellSizePixels;

  final ValueChanged<CellPosition?> onHoveredCell;

  @override
  State<CellHoverListener> createState() => _CellHoverListenerState();
}

class _CellHoverListenerState extends State<CellHoverListener> {
  CellPosition? _reportedCell;

  void _handleHoverPositionChanged(Offset? localPosition) {
    final cell = localPosition == null
        ? null
        : locateCell(
            localPosition,
            columnCount: widget.columnCount,
            rowCount: widget.rowCount,
            cellSizePixels: widget.cellSizePixels,
          );
    if (cell == _reportedCell) return;
    _reportedCell = cell;
    widget.onHoveredCell(cell);
  }

  @override
  Widget build(BuildContext context) => HoverPositionListener(
    onHoverPositionChanged: _handleHoverPositionChanged,
  );
}
