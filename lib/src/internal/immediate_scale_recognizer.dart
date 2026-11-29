import 'package:flutter/gestures.dart';

/// A scale recognizer that claims the gesture arena as soon as a second
/// pointer lands, so that competing taps and long presses of those pointers
/// are rejected immediately instead of firing when the pointers lift again.
class ImmediateScaleGestureRecognizer extends ScaleGestureRecognizer {
  final _allowedPointers = <int>{};

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _allowedPointers.add(event.pointer);
    if (_allowedPointers.length >= 2) resolve(GestureDisposition.accepted);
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
