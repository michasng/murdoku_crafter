import 'package:material_ui/material_ui.dart';

const _spanCellFraction = 0.6;
const _strokeWidthCellFraction = 0.08;

class ExclusionMark extends StatelessWidget {
  const ExclusionMark({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ExclusionMarkPainter(color: color),
    child: const SizedBox.expand(),
  );
}

class _ExclusionMarkPainter extends CustomPainter {
  const _ExclusionMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = size.shortestSide * (1 - _spanCellFraction) / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.shortestSide * _strokeWidthCellFraction
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(
        Offset(inset, inset),
        Offset(size.width - inset, size.height - inset),
        paint,
      )
      ..drawLine(
        Offset(size.width - inset, inset),
        Offset(inset, size.height - inset),
        paint,
      );
  }

  @override
  bool shouldRepaint(_ExclusionMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
