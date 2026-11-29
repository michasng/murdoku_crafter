import 'package:material_ui/material_ui.dart';

import 'view_transform_limits.dart';

/// The default view transform: content at its natural size, unmoved.
const defaultViewTransform = ViewTransform(scale: 1, pan: Offset.zero);

/// How a view's content is currently moved and scaled: [pan] shifts it in
/// view pixels, [scale] grows it proportionally from the center of the
/// view's slot.
@immutable
final class ViewTransform {
  /// Creates a transform that scales content by [scale] and moves it by
  /// [pan].
  const ViewTransform({required this.scale, required this.pan});

  /// The proportional zoom factor; 1 for the natural size.
  final double scale;

  /// The content's shift in view pixels.
  final Offset pan;

  /// This transform scaled by [factor] around [focalPoint], keeping the
  /// content under the focal point in place, within [limits].
  ViewTransform zoomedBy(
    double factor, {
    required Offset focalPoint,
    required Size viewportSize,
    required Size contentSize,
    required ViewTransformLimits limits,
  }) {
    final newScale = (scale * factor).clamp(limits.minScale, limits.maxScale);
    final effectiveFactor = newScale / scale;
    final focalShift = focalPoint - viewportSize.center(Offset.zero) - pan;
    return ViewTransform(
      scale: newScale,
      pan: pan + focalShift * (1 - effectiveFactor),
    ).clampedTo(
      viewportSize: viewportSize,
      contentSize: contentSize,
      limits: limits,
    );
  }

  /// This transform moved by [viewportDelta], within [limits].
  ViewTransform pannedBy(
    Offset viewportDelta, {
    required Size viewportSize,
    required Size contentSize,
    required ViewTransformLimits limits,
  }) => ViewTransform(scale: scale, pan: pan + viewportDelta).clampedTo(
    viewportSize: viewportSize,
    contentSize: contentSize,
    limits: limits,
  );

  /// This transform with its scale and pan pulled back into [limits].
  ViewTransform clampedTo({
    required Size viewportSize,
    required Size contentSize,
    required ViewTransformLimits limits,
  }) => ViewTransform(
    scale: scale.clamp(limits.minScale, limits.maxScale),
    pan: Offset(
      _clampedPanAxis(
        pan.dx,
        viewportExtent: viewportSize.width,
        contentExtent: contentSize.width,
        limits: limits,
      ),
      _clampedPanAxis(
        pan.dy,
        viewportExtent: viewportSize.height,
        contentExtent: contentSize.height,
        limits: limits,
      ),
    ),
  );

  /// The matrix that paints this transform about the center of the view's
  /// slot, for a [Transform] with that center as its origin.
  Matrix4 get matrix => Matrix4.translationValues(
    pan.dx,
    pan.dy,
    0,
  ).multiplied(Matrix4.diagonal3Values(scale, scale, 1));

  @override
  bool operator ==(Object other) =>
      other is ViewTransform && other.scale == scale && other.pan == pan;

  @override
  int get hashCode => Object.hash(scale, pan);

  double _clampedPanAxis(
    double pan, {
    required double viewportExtent,
    required double contentExtent,
    required ViewTransformLimits limits,
  }) {
    final scaledContentExtent = contentExtent * scale;
    final requiredVisibleExtent = limits.visibleStripPixels.clamp(
      0,
      scaledContentExtent,
    );
    final scaledHalfContent = scaledContentExtent / 2;
    final lowerPan =
        requiredVisibleExtent - viewportExtent / 2 - scaledHalfContent;
    final upperPan =
        viewportExtent / 2 - requiredVisibleExtent + scaledHalfContent;
    if (lowerPan > upperPan) return (lowerPan + upperPan) / 2;
    return pan.clamp(lowerPan, upperPan);
  }
}
