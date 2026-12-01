import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../view/index.dart';

/// Tracks single-pointer primary-button strokes over its space while
/// suppressing input during multi-touch gestures or view transforms reported by
/// a surrounding [ViewTransformScope].
class PrimaryPointerListener extends StatefulWidget {
  /// Creates a listener that reports primary-pointer strokes through
  /// [onStrokeStart], [onStrokeUpdate], and [onStrokeEnd].
  const PrimaryPointerListener({
    super.key,
    required this.onStrokeStart,
    required this.onStrokeUpdate,
    required this.onStrokeEnd,
  });

  /// Called with the local position when a single primary pointer presses down
  /// outside of a view transform.
  final ValueChanged<Offset> onStrokeStart;

  /// Called with the local position as the primary pointer drags outside of a
  /// view transform.
  final ValueChanged<Offset> onStrokeUpdate;

  /// Called when the active stroke ends due to pointer release, cancel, a
  /// second pointer pressing down, or a view transform starting.
  final VoidCallback onStrokeEnd;

  @override
  State<PrimaryPointerListener> createState() => _PrimaryPointerListenerState();
}

class _PrimaryPointerListenerState extends State<PrimaryPointerListener> {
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
    final wasViewTransforming = _isViewTransforming;
    _isViewTransforming = _viewTransformScope?.isTransforming.value ?? false;
    if (_isViewTransforming && !wasViewTransforming) widget.onStrokeEnd();
  }

  void _press(PointerDownEvent event) {
    _pressedPointerCount++;
    if (_pressedPointerCount > 1 || _isViewTransforming) {
      widget.onStrokeEnd();
      return;
    }
    if (event.buttons != kPrimaryButton) return;
    widget.onStrokeStart(event.localPosition);
  }

  void _drag(PointerMoveEvent event) {
    if (_pressedPointerCount > 1 || _isViewTransforming) return;
    if (event.buttons != kPrimaryButton) return;
    widget.onStrokeUpdate(event.localPosition);
  }

  void _release(PointerEvent event) {
    if (_pressedPointerCount > 0) _pressedPointerCount--;
    widget.onStrokeEnd();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: _press,
    onPointerMove: _drag,
    onPointerUp: _release,
    onPointerCancel: _release,
    child: const SizedBox.expand(),
  );
}
