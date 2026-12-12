import 'dart:math';
import 'dart:ui';

/// The part of a skin image of [imageSize] that is shown as its cutout: the
/// top-left square as wide as the narrower side.
Rect skinCutoutSource(Size imageSize) {
  final sidePixels = min(imageSize.width, imageSize.height);
  return Rect.fromLTWH(0, 0, sidePixels, sidePixels);
}
