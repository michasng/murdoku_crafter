import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../view/index.dart';
import 'locate_border_edge.dart';

/// Reports the nearest valid wall edge on [puzzle] when a single primary
/// pointer (mouse, touch or pen) presses down within the edge hit zone.
/// Dragging does not report additional edges (click-only). A second pointer
/// and a view transform gesture reported by a surrounding [ViewTransformScope]
/// suppress reporting until every pointer is up again.
class BorderEdgePointerListener extends StatefulWidget {
  /// Creates a click-only border-edge listener over [puzzle] with cells of
  /// [cellSizePixels], whose grid top-left sits at [gridOriginOffset] inside
  /// this widget's local coordinates.
  const BorderEdgePointerListener({
    super.key,
    required this.puzzle,
    required this.cellSizePixels,
    required this.gridOriginOffset,
    required this.onBorderEdgePointed,
  });

  /// The puzzle whose wall edges are hit-tested.
  final Puzzle puzzle;

  /// The width and height of one cell.
  final double cellSizePixels;

  /// The offset of cell `(0, 0)`'s top-left corner in this widget's local
  /// coordinate space.
  final Offset gridOriginOffset;

  /// Called with the wall edge clicked by the primary pointer.
  final ValueChanged<BorderEdge> onBorderEdgePointed;

  @override
  State<BorderEdgePointerListener> createState() =>
      _BorderEdgePointerListenerState();
}

class _BorderEdgePointerListenerState extends State<BorderEdgePointerListener> {
  var _pressedPointerCount = 0;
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

  void _handleViewTransformChanged() {
    _isViewTransforming = _viewTransformScope?.isTransforming.value ?? false;
  }

  void _press(PointerDownEvent event) {
    _pressedPointerCount++;
    if (_pressedPointerCount > 1 || _isViewTransforming) return;
    if (event.buttons != kPrimaryButton) return;
    final edge = locateBorderEdge(
      event.localPosition - widget.gridOriginOffset,
      puzzle: widget.puzzle,
      cellSizePixels: widget.cellSizePixels,
    );
    if (edge != null) widget.onBorderEdgePointed(edge);
  }

  void _release(PointerEvent event) {
    if (_pressedPointerCount > 0) _pressedPointerCount--;
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: _press,
    onPointerUp: _release,
    onPointerCancel: _release,
    child: const SizedBox.expand(),
  );
}
