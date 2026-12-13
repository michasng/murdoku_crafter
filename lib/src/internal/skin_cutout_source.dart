import 'dart:math';
import 'dart:ui';

Rect skinCutoutSource(Size imageSize) {
  final sidePixels = min(imageSize.width, imageSize.height);
  return Rect.fromLTWH(0, 0, sidePixels, sidePixels);
}
