import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../view/index.dart';
import 'locate_cell.dart';

class CellGestureDetector extends StatefulWidget {
  const CellGestureDetector({
    super.key,
    required this.columnCount,
    required this.rowCount,
    required this.cellSizePixels,
    this.onCellTapped,
    this.onCellHeld,
  });

  final int columnCount;

  final int rowCount;

  final double cellSizePixels;

  final ValueChanged<CellPosition>? onCellTapped;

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
