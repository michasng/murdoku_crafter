import 'package:flutter/gestures.dart';

/// A scale recognizer that claims the gesture arena as soon as a second
/// pointer lands, so that competing taps and long presses of those pointers
/// are rejected immediately instead of firing when the pointers lift again;
/// and that never accepts a single pointer, however far it drifts, so that
/// its taps and long presses stay intact.
class ImmediateScaleGestureRecognizer extends ScaleGestureRecognizer {
  final _allowedPointers = <int>{};

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _allowedPointers.add(event.pointer);
    if (_allowedPointers.length >= 2) resolve(GestureDisposition.accepted);
  }

  @override
  void resolve(GestureDisposition disposition) {
    // A single pointer never starts a view transform, so its arena entry
    // stays free for the child's taps and long presses. Trackpad gestures
    // count as multi-pointer: the platform only reports them for two or
    // more fingers. The allowed pointers count ahead of the tracked ones
    // while a pointer down is still being dispatched.
    final isMultiPointer = _allowedPointers.length >= 2 || pointerCount >= 2;
    if (disposition == GestureDisposition.accepted && !isMultiPointer) {
      return;
    }
    super.resolve(disposition);
  }

  @override
  void rejectGesture(int pointer) {
    super.rejectGesture(pointer);
    _allowedPointers.remove(pointer);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    super.didStopTrackingLastPointer(pointer);
    _allowedPointers.clear();
  }
}
