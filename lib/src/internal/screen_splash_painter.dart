import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The flat red of the screen's blood splashes, matching the map art's
/// flat fills.
const _splashColor = Color(0xFFB03A3A);

/// The splatter's blob radii, as a fraction of the canvas's shortest
/// side, sweeping once around the blob's center.
const _blobRadiiFractions = [
  0.30,
  0.24,
  0.32,
  0.22,
  0.28,
  0.20,
  0.31,
  0.25,
  0.33,
  0.23,
  0.27,
  0.29,
];

/// The splatter's droplets: where they sit within the canvas, as
/// fractions of its width and height, and how wide they are as a
/// fraction of its shortest side.
const _droplets = [
  (dx: 0.62, dy: 0.42, width: 0.020),
  (dx: 0.48, dy: 0.60, width: 0.014),
  (dx: 0.70, dy: 0.58, width: 0.018),
  (dx: 0.35, dy: 0.36, width: 0.012),
  (dx: 0.58, dy: 0.72, width: 0.016),
  (dx: 0.42, dy: 0.28, width: 0.010),
  (dx: 0.78, dy: 0.34, width: 0.012),
  (dx: 0.30, dy: 0.68, width: 0.014),
  (dx: 0.66, dy: 0.80, width: 0.010),
  (dx: 0.24, dy: 0.50, width: 0.008),
];

/// Paints the flat vector splatter that briefly covers the whole
/// screen when the knife hits.
final class ScreenSplashPainter extends CustomPainter {
  /// Creates a painter for the screen's blood splatter.
  const ScreenSplashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final splashPaint = Paint()..color = _splashColor;
    canvas.drawPath(_blobPath(size), splashPaint);
    for (final droplet in _droplets) {
      canvas.drawCircle(
        Offset(droplet.dx * size.width, droplet.dy * size.height),
        droplet.width * size.shortestSide,
        splashPaint,
      );
    }
  }

  @override
  bool shouldRepaint(ScreenSplashPainter oldDelegate) => false;

  Path _blobPath(Size size) {
    final scale = size.shortestSide;
    final center = Offset(0.52 * size.width, 0.46 * size.height);
    final points = [
      for (var index = 0; index < _blobRadiiFractions.length; index++)
        center +
            Offset(
                  math.cos(index * 2 * math.pi / _blobRadiiFractions.length),
                  math.sin(index * 2 * math.pi / _blobRadiiFractions.length),
                ) *
                (_blobRadiiFractions[index] * scale),
    ];
    Offset midpoint(Offset first, Offset second) => (first + second) / 2;
    final path = Path()
      ..moveTo(
        midpoint(points[0], points[1]).dx,
        midpoint(points[0], points[1]).dy,
      );
    for (var index = 1; index <= points.length; index++) {
      final current = points[index % points.length];
      final next = points[(index + 1) % points.length];
      final middle = midpoint(current, next);
      path.quadraticBezierTo(current.dx, current.dy, middle.dx, middle.dy);
    }
    return path..close();
  }
}
