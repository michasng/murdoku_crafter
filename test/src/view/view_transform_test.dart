import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:murdoku_crafter/src/view/index.dart';

void main() {
  group('ViewTransform', () {
    const viewportSize = Size(1000, 600);
    const contentSize = Size(500, 500);
    const limits = defaultViewTransformLimits;

    test('given the default view transform, then nothing is moved or '
        'scaled', () {
      expect(defaultViewTransform.scale, 1);
      expect(defaultViewTransform.pan, Offset.zero);
      expect(defaultViewTransform.matrix, Matrix4.identity());
    });

    test('given the same scale and pan, then transforms are equal', () {
      expect(
        const ViewTransform(scale: 1, pan: Offset.zero),
        defaultViewTransform,
      );
    });

    test('when zoomed toward a focal point, then the content under it stays '
        'in place', () {
      const focalPoint = Offset(250, 300);

      final transform = defaultViewTransform.zoomedBy(
        2,
        focalPoint: focalPoint,
        viewportSize: viewportSize,
        contentSize: contentSize,
        limits: limits,
      );

      final viewCenter = viewportSize.center(Offset.zero);
      final contentUnderFocalBefore =
          viewCenter + (focalPoint - viewCenter) / defaultViewTransform.scale;
      final contentUnderFocalAfter =
          viewCenter +
          (focalPoint - viewCenter - transform.pan) / transform.scale;
      expect(contentUnderFocalAfter, contentUnderFocalBefore);
    });

    test('when zoomed toward the upper left, then the pan follows the focal '
        'point', () {
      final transform = defaultViewTransform.zoomedBy(
        2,
        focalPoint: const Offset(250, 300),
        viewportSize: viewportSize,
        contentSize: contentSize,
        limits: limits,
      );

      expect(transform.scale, 2);
      expect(transform.pan, const Offset(250, 0));
    });

    test('when zoomed past the limits, then the scale stops at them', () {
      final zoomedIn = defaultViewTransform.zoomedBy(
        100,
        focalPoint: Offset.zero,
        viewportSize: viewportSize,
        contentSize: contentSize,
        limits: limits,
      );
      final zoomedOut = defaultViewTransform.zoomedBy(
        0.001,
        focalPoint: Offset.zero,
        viewportSize: viewportSize,
        contentSize: contentSize,
        limits: limits,
      );

      expect(zoomedIn.scale, limits.maxScale);
      expect(zoomedOut.scale, limits.minScale);
    });

    test('given the maximum scale, when zooming in further, then nothing '
        'changes', () {
      final atMaximum = defaultViewTransform.zoomedBy(
        100,
        focalPoint: Offset.zero,
        viewportSize: viewportSize,
        contentSize: contentSize,
        limits: limits,
      );

      final beyond = atMaximum.zoomedBy(
        1.5,
        focalPoint: const Offset(250, 300),
        viewportSize: viewportSize,
        contentSize: contentSize,
        limits: limits,
      );

      expect(beyond, atMaximum);
    });

    test('when panned far away, then a strip of the content stays visible', () {
      final pannedRight = defaultViewTransform.pannedBy(
        const Offset(10000, 10000),
        viewportSize: viewportSize,
        contentSize: contentSize,
        limits: limits,
      );
      final pannedLeft = defaultViewTransform.pannedBy(
        const Offset(-10000, -10000),
        viewportSize: viewportSize,
        contentSize: contentSize,
        limits: limits,
      );

      expect(pannedRight.pan, const Offset(702, 502));
      expect(pannedLeft.pan, const Offset(-702, -502));
    });

    test('given content smaller than the required strip, when panned, then '
        'half of it stays visible', () {
      final transform = defaultViewTransform.pannedBy(
        const Offset(10000, 10000),
        viewportSize: viewportSize,
        contentSize: const Size(20, 20),
        limits: limits,
      );

      expect(transform.pan, const Offset(490, 290));
    });

    test('when the view shrinks, then the pan is pulled back to the visible '
        'strip', () {
      final panned = defaultViewTransform.pannedBy(
        const Offset(10000, 10000),
        viewportSize: viewportSize,
        contentSize: contentSize,
        limits: limits,
      );

      final reclamped = panned.clampedTo(
        viewportSize: const Size(500, 400),
        contentSize: contentSize,
        limits: limits,
      );

      expect(reclamped.pan, const Offset(452, 402));
    });

    test('given a view smaller than the required strip, when panned, then '
        'the content is centered', () {
      final transform = defaultViewTransform.pannedBy(
        const Offset(1000, 1000),
        viewportSize: const Size(40, 40),
        contentSize: const Size(48, 48),
        limits: limits,
      );

      expect(transform.pan, Offset.zero);
    });

    test('when clamped, then an out-of-bounds scale is pulled back', () {
      const transform = ViewTransform(scale: 5, pan: Offset.zero);

      final clamped = transform.clampedTo(
        viewportSize: viewportSize,
        contentSize: contentSize,
        limits: limits,
      );

      expect(clamped.scale, limits.maxScale);
    });
  });
}
