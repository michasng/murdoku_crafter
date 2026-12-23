import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../internal/immediate_scale_recognizer.dart';
import 'view_transform.dart';
import 'view_transform_controller.dart';
import 'view_transform_limits.dart';
import 'view_transform_scope.dart';

const defaultWheelZoomStep = 1.2;

// By default single-pointer input stays with the child; enabling
// single-pointer pan lets primary drags pan instead. A second pointer cancels
// child taps and long presses.
class TransformableView extends StatefulWidget {
  const TransformableView({
    super.key,
    required this.child,
    this.controller,
    this.limits = defaultViewTransformLimits,
    this.wheelZoomStep = defaultWheelZoomStep,
    this.contentSizeFor,
    this.singlePointerPan = false,
  });

  final Widget child;

  final ViewTransformController? controller;

  final ViewTransformLimits limits;

  final double wheelZoomStep;

  // The content must be centered in the slot.
  final Size Function(Size slotSize)? contentSizeFor;

  final bool singlePointerPan;

  @override
  State<TransformableView> createState() => _TransformableViewState();
}

class _TransformableViewState extends State<TransformableView> {
  late final ViewTransformController _controller;
  var _ownsController = false;
  final _isTransforming = ValueNotifier(false);

  var _isButtonDragging = false;
  var _isScaleGesture = false;
  var _isMultiPointer = false;
  var _pressedPointerCount = 0;
  int? _panDragPointer;
  var _lastScale = 1.0;

  Offset? _panZoomAnchor;

  var _panZoomHasScaled = false;

  var _viewportSize = Size.zero;
  var _contentSize = Size.zero;
  Size? _lastSeenViewportSize;
  Size? _lastSeenContentSize;

  @override
  void initState() {
    super.initState();
    _adoptController();
  }

  @override
  void didUpdateWidget(TransformableView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) _adoptController();
    if (widget.limits != oldWidget.limits) _reclamp();
  }

  @override
  void dispose() {
    _isTransforming.dispose();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _adoptController() {
    if (_ownsController) _controller.dispose();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? ViewTransformController();
  }

  void _updateTransform(ViewTransform Function(ViewTransform) update) =>
      _controller.value = update(_controller.value);

  void _panBy(Offset delta) => _updateTransform(
    (transform) => transform.pannedBy(
      delta,
      viewportSize: _viewportSize,
      contentSize: _contentSize,
      limits: widget.limits,
    ),
  );

  void _zoomAt(double factor, Offset focalPoint) => _updateTransform(
    (transform) => transform.zoomedBy(
      factor,
      focalPoint: focalPoint,
      viewportSize: _viewportSize,
      contentSize: _contentSize,
      limits: widget.limits,
    ),
  );

  void _reclamp() => _updateTransform(
    (transform) => transform.clampedTo(
      viewportSize: _viewportSize,
      contentSize: _contentSize,
      limits: widget.limits,
    ),
  );

  void _handlePointerSignal(PointerSignalEvent event) {
    const wheelNotchScrollDelta = 100.0;
    switch (event) {
      case PointerScrollEvent(
        kind: PointerDeviceKind.trackpad,
        scrollDelta: final scrollDelta,
      ):
        _panBy(-scrollDelta);
      case PointerScrollEvent(
            scrollDelta: final scrollDelta,
            localPosition: final localPosition,
          )
          when scrollDelta.dy != 0:
        _zoomAt(
          pow(
            widget.wheelZoomStep,
            -scrollDelta.dy / wheelNotchScrollDelta,
          ).toDouble(),
          localPosition,
        );
      case PointerScaleEvent(
        scale: final scale,
        localPosition: final localPosition,
      ):
        _zoomAt(scale, localPosition);
      default:
        break;
    }
  }

  void _handlePointerDown(PointerDownEvent event) {
    _pressedPointerCount++;
    if (_pressedPointerCount >= 2) {
      _panDragPointer = null;
      _setButtonDragging(false);
      _setMultiPointer(true);
      return;
    }
    final isPanButton =
        event.buttons == kSecondaryButton ||
        event.buttons == kMiddleMouseButton ||
        (widget.singlePointerPan &&
            (event.buttons == kPrimaryButton ||
                event.kind == PointerDeviceKind.touch));
    if (!isPanButton || _panDragPointer != null) return;
    _panDragPointer = event.pointer;
    _setButtonDragging(true);
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (_panDragPointer != event.pointer) return;
    _panBy(event.delta);
  }

  void _handlePointerFinished(PointerEvent event) {
    if (_pressedPointerCount > 0) _pressedPointerCount--;
    if (_pressedPointerCount == 0) _setMultiPointer(false);
    if (_panDragPointer != event.pointer) return;
    _panDragPointer = null;
    _setButtonDragging(false);
  }

  void _handlePanZoomStart(PointerPanZoomStartEvent event) {
    _panZoomAnchor = event.localPosition;
    _panZoomHasScaled = false;
  }

  void _handlePanZoomFinished(PointerPanZoomEndEvent event) {
    _panZoomAnchor = null;
  }

  void _handleScaleStart(ScaleStartDetails details) {
    if (details.pointerCount < 2) return;
    _lastScale = 1;
    _setScaleGesture(true);
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount < 2) return;
    if (!_isScaleGesture) {
      // The gesture began as a single-pointer drag and gained a finger.
      _lastScale = details.scale;
      _setScaleGesture(true);
    }
    final panZoomAnchor = _panZoomAnchor;
    if (panZoomAnchor != null) {
      // A trackpad gesture pans only until it scales: past that point its
      // pan offsets describe the platform's zoom pivot rather than a focal
      // point, so the zoom scales around where the gesture began instead.
      if (!_panZoomHasScaled && details.scale == 1) {
        _panBy(details.focalPointDelta);
      } else {
        _panZoomHasScaled = true;
        _zoomAt(details.scale / _lastScale, panZoomAnchor);
      }
    } else {
      _updateTransform((transform) {
        final panned = transform.pannedBy(
          details.focalPointDelta,
          viewportSize: _viewportSize,
          contentSize: _contentSize,
          limits: widget.limits,
        );
        return panned.zoomedBy(
          details.scale / _lastScale,
          focalPoint: details.localFocalPoint,
          viewportSize: _viewportSize,
          contentSize: _contentSize,
          limits: widget.limits,
        );
      });
    }
    _lastScale = details.scale;
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    if (!_isScaleGesture) return;
    _lastScale = 1;
    _setScaleGesture(false);
  }

  void _setButtonDragging(bool active) {
    _isButtonDragging = active;
    _syncIsTransforming();
  }

  void _setScaleGesture(bool active) {
    _isScaleGesture = active;
    _syncIsTransforming();
  }

  void _setMultiPointer(bool active) {
    _isMultiPointer = active;
    _syncIsTransforming();
  }

  void _syncIsTransforming() => _isTransforming.value =
      _isButtonDragging || _isScaleGesture || _isMultiPointer;

  void _rememberSizes(Size viewportSize, Size contentSize) {
    final lastViewportSize = _lastSeenViewportSize;
    final lastContentSize = _lastSeenContentSize;
    _lastSeenViewportSize = viewportSize;
    _lastSeenContentSize = contentSize;
    final hasChangedSizes =
        lastViewportSize != null &&
        (lastViewportSize != viewportSize || lastContentSize != contentSize);
    if (!hasChangedSizes) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _reclamp();
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      assert(
        constraints.hasBoundedWidth && constraints.hasBoundedHeight,
        'TransformableView needs a bounded slot.',
      );
      final viewportSize = constraints.biggest;
      final contentSize =
          widget.contentSizeFor?.call(viewportSize) ?? viewportSize;
      _rememberSizes(viewportSize, contentSize);
      _viewportSize = viewportSize;
      _contentSize = contentSize;
      return ValueListenableBuilder(
        valueListenable: _isTransforming,
        builder: (context, isTransforming, _) => MouseRegion(
          cursor: isTransforming
              ? SystemMouseCursors.grabbing
              : MouseCursor.defer,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerSignal: _handlePointerSignal,
            onPointerDown: _handlePointerDown,
            onPointerMove: _handlePointerMove,
            onPointerUp: _handlePointerFinished,
            onPointerCancel: _handlePointerFinished,
            onPointerPanZoomStart: _handlePanZoomStart,
            onPointerPanZoomEnd: _handlePanZoomFinished,
            child: RawGestureDetector(
              behavior: HitTestBehavior.opaque,
              gestures: {
                ImmediateScaleGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<
                      ImmediateScaleGestureRecognizer
                    >(() => ImmediateScaleGestureRecognizer(), (recognizer) {
                      recognizer
                        ..onStart = _handleScaleStart
                        ..onUpdate = _handleScaleUpdate
                        ..onEnd = _handleScaleEnd;
                    }),
              },
              child: ViewTransformScope(
                isTransforming: _isTransforming,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => ClipRect(
                    child: Transform(
                      origin: viewportSize.center(Offset.zero),
                      transform: _controller.value.matrix,
                      child: widget.child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
