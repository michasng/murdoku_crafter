import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

final class ScreenSplashPainter extends CustomPainter {
  const ScreenSplashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Flat fill, like the grid art.
    final splashPaint = Paint()..color = const Color(0xFFB03A3A);
    canvas.drawPath(_blobPath(size), splashPaint);
    // Droplets span the whole screen, edges included, so the splash covers it
    // all.
    const droplets = [
      (dx: 0.02, dy: 0.50, radius: 0.030),
      (dx: 0.98, dy: 0.55, radius: 0.026),
      (dx: 0.50, dy: 0.03, radius: 0.028),
      (dx: 0.46, dy: 0.97, radius: 0.024),
      (dx: 0.03, dy: 0.06, radius: 0.024),
      (dx: 0.95, dy: 0.05, radius: 0.020),
      (dx: 0.05, dy: 0.93, radius: 0.022),
      (dx: 0.94, dy: 0.95, radius: 0.018),
      (dx: 0.24, dy: 0.26, radius: 0.016),
      (dx: 0.74, dy: 0.22, radius: 0.014),
      (dx: 0.22, dy: 0.76, radius: 0.012),
      (dx: 0.76, dy: 0.74, radius: 0.018),
      (dx: 0.62, dy: 0.42, radius: 0.020),
      (dx: 0.40, dy: 0.62, radius: 0.014),
      (dx: 0.72, dy: 0.64, radius: 0.016),
      (dx: 0.34, dy: 0.34, radius: 0.010),
      (dx: 0.86, dy: 0.40, radius: 0.012),
      (dx: 0.16, dy: 0.60, radius: 0.010),
    ];
    for (final droplet in droplets) {
      canvas.drawCircle(
        Offset(droplet.dx * size.width, droplet.dy * size.height),
        droplet.radius * size.shortestSide,
        splashPaint,
      );
    }
  }

  @override
  bool shouldRepaint(ScreenSplashPainter oldDelegate) => false;

  Path _blobPath(Size size) {
    const radiiFractions = [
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
    const fullTurnRadians = 2 * math.pi;
    final scale = size.shortestSide;
    final center = Offset(0.52 * size.width, 0.46 * size.height);
    final points = [
      for (var index = 0; index < radiiFractions.length; index++)
        center +
            Offset(
                  math.cos(index * fullTurnRadians / radiiFractions.length),
                  math.sin(index * fullTurnRadians / radiiFractions.length),
                ) *
                (radiiFractions[index] * scale),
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
