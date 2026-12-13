import 'package:material_ui/material_ui.dart';

import 'view_transform_limits.dart';

const defaultViewTransform = ViewTransform(scale: 1, pan: Offset.zero);

@immutable
final class ViewTransform {
  const ViewTransform({required this.scale, required this.pan});

  final double scale;

  final Offset pan;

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

  // Only correct when the Transform's origin is the slot's center.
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
