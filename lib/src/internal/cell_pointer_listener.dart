import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'cell_stroke_tracker.dart';
import 'primary_pointer_listener.dart';

class CellPointerListener extends StatefulWidget {
  const CellPointerListener({
    super.key,
    required this.columnCount,
    required this.rowCount,
    required this.cellSizePixels,
    required this.onCellPointed,
    this.onStrokeEnd,
    this.dragEnabled = true,
  });

  final int columnCount;

  final int rowCount;

  final double cellSizePixels;

  final ValueChanged<CellPosition> onCellPointed;

  final VoidCallback? onStrokeEnd;

  final bool dragEnabled;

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
    if (!widget.dragEnabled) return;
    _strokeTracker.update(
      localPosition,
      columnCount: widget.columnCount,
      rowCount: widget.rowCount,
      cellSizePixels: widget.cellSizePixels,
      onCellPointed: widget.onCellPointed,
    );
  }

  void _endStroke() {
    _strokeTracker.reset();
    widget.onStrokeEnd?.call();
  }

  @override
  Widget build(BuildContext context) => PrimaryPointerListener(
    onStrokeStart: _startStroke,
    onStrokeUpdate: _updateStroke,
    onStrokeEnd: _endStroke,
  );
}
