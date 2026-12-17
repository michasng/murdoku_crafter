import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

class HoverPositionListener extends StatefulWidget {
  const HoverPositionListener({
    super.key,
    required this.onHoverPositionChanged,
  });

  final ValueChanged<Offset?> onHoverPositionChanged;

  @override
  State<HoverPositionListener> createState() => _HoverPositionListenerState();
}

class _HoverPositionListenerState extends State<HoverPositionListener> {
  var _pressedPointerCount = 0;
  var _isPanZooming = false;

  bool _supportsHover(PointerDeviceKind kind) =>
      kind == PointerDeviceKind.mouse || kind == PointerDeviceKind.stylus;

  void _hover(PointerHoverEvent event) {
    // Touch pointers can emit hover events on web when leaving after release.
    if (!_supportsHover(event.kind) ||
        _pressedPointerCount > 0 ||
        _isPanZooming) {
      return;
    }
    widget.onHoverPositionChanged(event.localPosition);
  }

  void _press(PointerDownEvent event) {
    _pressedPointerCount++;
    widget.onHoverPositionChanged(null);
  }

  void _release(PointerUpEvent event) {
    if (_pressedPointerCount > 0) _pressedPointerCount--;
    if (_pressedPointerCount > 0 || event.kind != PointerDeviceKind.mouse) {
      return;
    }
    widget.onHoverPositionChanged(event.localPosition);
  }

  void _cancel(PointerCancelEvent event) {
    if (_pressedPointerCount > 0) _pressedPointerCount--;
  }

  void _startPanZoom(PointerPanZoomStartEvent event) {
    _isPanZooming = true;
    widget.onHoverPositionChanged(null);
  }

  void _endPanZoom(PointerPanZoomEndEvent event) => _isPanZooming = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    opaque: false,
    onHover: _hover,
    onExit: (_) => widget.onHoverPositionChanged(null),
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
