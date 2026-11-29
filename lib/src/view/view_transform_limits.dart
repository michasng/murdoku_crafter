import 'package:material_ui/material_ui.dart';

/// How far a [TransformableView] may scale its content, and how much of
/// it must stay visible.
@immutable
final class ViewTransformLimits {
  /// Creates limits with the given bounds.
  const ViewTransformLimits({
    this.minScale = 0.5,
    this.maxScale = 2,
    this.visibleStripPixels = 48,
  });

  /// The smallest proportional zoom factor.
  final double minScale;

  /// The largest proportional zoom factor.
  final double maxScale;

  /// How much of the content must stay visible along each axis, in view
  /// pixels.
  final double visibleStripPixels;
}

/// The limits content is transformed with by default: 0.5 to 2 times its
/// size, always keeping part of it visible.
const defaultViewTransformLimits = ViewTransformLimits();
