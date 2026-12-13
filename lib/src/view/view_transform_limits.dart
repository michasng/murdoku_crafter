import 'package:material_ui/material_ui.dart';

@immutable
final class ViewTransformLimits {
  const ViewTransformLimits({
    this.minScale = 0.5,
    this.maxScale = 2,
    this.visibleStripPixels = 48,
  });

  final double minScale;

  final double maxScale;

  final double visibleStripPixels;
}

const defaultViewTransformLimits = ViewTransformLimits();
