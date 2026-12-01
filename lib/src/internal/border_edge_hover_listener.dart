import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'locate_border_edge.dart';

/// Reports the nearest valid wall edge on [puzzle] that a hovering pointer
/// (mouse or pen) is near while no pointer button is pressed and no pan-zoom
/// runs: `null` when away from valid walls, when the pointer leaves, presses a
/// button, or pans or zooms the content.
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
  });

  /// The puzzle whose wall edges are hit-tested.
  final Puzzle puzzle;

  /// The width and height of one cell.
  final double cellSizePixels;

  /// The offset of cell `(0, 0)`'s top-left corner in this widget's local
  /// coordinate space.
  final Offset gridOriginOffset;

  /// Called with the hovered wall edge whenever it changes, and with `null`
  /// when the pointer stops hovering a valid wall edge.
  final ValueChanged<BorderEdge?> onHoveredBorderEdge;

  @override
  State<BorderEdgeHoverListener> createState() =>
      _BorderEdgeHoverListenerState();
}

class _BorderEdgeHoverListenerState extends State<BorderEdgeHoverListener> {
  BorderEdge? _reportedEdge;
  var _pressedPointerCount = 0;
  var _isPanZooming = false;

  void _hover(PointerHoverEvent event) {
    if (_pressedPointerCount > 0 || _isPanZooming) return;
    _reportEdgeAt(event.localPosition);
  }

  void _press(PointerDownEvent event) {
    _pressedPointerCount++;
    _report(null);
  }

  void _release(PointerUpEvent event) {
    if (_pressedPointerCount > 0) _pressedPointerCount--;
    if (_pressedPointerCount > 0 || event.kind != PointerDeviceKind.mouse) {
      return;
    }
    _reportEdgeAt(event.localPosition);
  }

  void _cancel(PointerCancelEvent event) {
    if (_pressedPointerCount > 0) _pressedPointerCount--;
  }

  void _startPanZoom(PointerPanZoomStartEvent event) {
    _isPanZooming = true;
    _report(null);
  }

  void _endPanZoom(PointerPanZoomEndEvent event) => _isPanZooming = false;

  void _reportEdgeAt(Offset localPosition) => _report(
    locateBorderEdge(
      localPosition - widget.gridOriginOffset,
      puzzle: widget.puzzle,
      cellSizePixels: widget.cellSizePixels,
    ),
  );

  void _report(BorderEdge? edge) {
    if (edge == _reportedEdge) return;
    _reportedEdge = edge;
    widget.onHoveredBorderEdge(edge);
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    opaque: false,
    onHover: _hover,
    onExit: (_) => _report(null),
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _press,
      onPointerUp: _release,
      onPointerCancel: _cancel,
      onPointerPanZoomStart: _startPanZoom,
      onPointerPanZoomEnd: _endPanZoom,
      child: const SizedBox.expand(),
    ),
  );
}
