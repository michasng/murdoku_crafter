import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../view/index.dart';
import 'locate_cell.dart';

/// Reports cells of a grid that are tapped, and cells that are held by a
/// long press. A view transform gesture reported by a surrounding
/// [ViewTransformScope] pauses the reporting while it lasts.
class CellGestureDetector extends StatefulWidget {
  /// Creates a detector over a grid of [columnCount] by [rowCount] square
  /// cells of [cellSizePixels].
  const CellGestureDetector({
    super.key,
    required this.columnCount,
    required this.rowCount,
    required this.cellSizePixels,
    this.onCellTapped,
    this.onCellHeld,
  });

  /// The number of columns of the grid.
  final int columnCount;

  /// The number of rows of the grid.
  final int rowCount;

  /// The width and height of one cell.
  final double cellSizePixels;

  /// Called with each tapped cell, if given.
  final ValueChanged<CellPosition>? onCellTapped;

  /// Called with each cell long pressed, if given.
  final ValueChanged<CellPosition>? onCellHeld;

  @override
  State<CellGestureDetector> createState() => _CellGestureDetectorState();
}

class _CellGestureDetectorState extends State<CellGestureDetector> {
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

  void _handleViewTransformChanged() =>
      _isViewTransforming = _viewTransformScope?.isTransforming.value ?? false;

  void _report(Offset localPosition, ValueChanged<CellPosition>? callback) {
    if (callback == null || _isViewTransforming) return;
    final cell = locateCell(
      localPosition,
      columnCount: widget.columnCount,
      rowCount: widget.rowCount,
      cellSizePixels: widget.cellSizePixels,
    );
    if (cell != null) callback(cell);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapUp: (details) => _report(details.localPosition, widget.onCellTapped),
    onLongPressStart: (details) =>
        _report(details.localPosition, widget.onCellHeld),
    child: const SizedBox.expand(),
  );
}
