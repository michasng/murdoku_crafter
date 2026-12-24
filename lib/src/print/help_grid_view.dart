import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'help_grid.dart';

class HelpGridView extends StatelessWidget {
  const HelpGridView({super.key, required this.grid});

  final HelpGrid grid;

  @override
  Widget build(BuildContext context) {
    final cellSize = grid.rowCount <= 3 ? 24.0 : 22.0;
    return SizedBox(
      width: grid.columnCount * cellSize,
      height: grid.rowCount * cellSize,
      child: CustomPaint(painter: _HelpGridPainter(grid)),
    );
  }
}

class _HelpGridPainter extends CustomPainter {
  _HelpGridPainter(this.grid);

  static const _greenAreaColor = Color(0xFFC2D49E);
  static const _gridLineColor = Color(0xFF8A8A8A);
  static const _exclusionMarkColor = Color(0xFF8A8A8A);
  static const _positiveMarkerColor = Color(0xFF4F8A3B);
  static const _objectMarkerColor = Color(0xFFF4C522);

  final HelpGrid grid;

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / grid.columnCount;
    _paintAreas(canvas, cellSize);
    _paintCellLines(canvas, cellSize);
    _paintAreaEdges(canvas, cellSize);
    _paintMarkers(canvas, cellSize);
    _paintWindows(canvas, cellSize);
  }

  void _paintAreas(Canvas canvas, double cellSize) {
    final whitePaint = Paint()..color = Colors.white;
    final greenPaint = Paint()..color = _greenAreaColor;
    for (final MapEntry(key: cell, value: area) in grid.areas.entries) {
      final paint = switch (area) {
        HelpGridArea.white => whitePaint,
        HelpGridArea.green => greenPaint,
      };
      canvas.drawRect(_cellRect(cell, cellSize), paint);
    }
  }

  void _paintCellLines(Canvas canvas, double cellSize) {
    final paint = Paint()
      ..color = _gridLineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = cellSize * 0.03;
    for (final cell in grid.areas.keys) {
      canvas.drawRect(_cellRect(cell, cellSize), paint);
    }
  }

  void _paintAreaEdges(Canvas canvas, double cellSize) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = cellSize * 0.09
      ..strokeCap = StrokeCap.square;
    for (final (start, end) in grid.areaEdges) {
      canvas.drawLine(start * cellSize, end * cellSize, paint);
    }
  }

  void _paintMarkers(Canvas canvas, double cellSize) {
    for (final MapEntry(key: cell, value: marker) in grid.markers.entries) {
      final rect = _cellRect(cell, cellSize);
      switch (marker) {
        case HelpGridMarker.personA:
          _paintPersonLabel(canvas, rect, cellSize, 'a');
        case HelpGridMarker.personB:
          _paintPersonLabel(canvas, rect, cellSize, 'b');
        case HelpGridMarker.exclusion:
          _paintExclusionMark(canvas, rect, cellSize);
        case HelpGridMarker.check:
          _paintCheckmark(canvas, rect, cellSize);
        case HelpGridMarker.dot:
          _paintCircleMarker(
            canvas,
            rect,
            radius: cellSize * 0.27,
            fillColor: _positiveMarkerColor,
            strokeWidth: cellSize * 0.045,
          );
        case HelpGridMarker.object:
          _paintCircleMarker(
            canvas,
            rect,
            radius: cellSize * 0.25,
            fillColor: _objectMarkerColor,
            strokeWidth: cellSize * 0.05,
          );
      }
    }
  }

  void _paintPersonLabel(
    Canvas canvas,
    Rect rect,
    double cellSize,
    String label,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: cellSize * 0.66,
          fontWeight: FontWeight.w800,
          color: Colors.black,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final offset = Offset(
      rect.center.dx - painter.width / 2,
      rect.center.dy - painter.height / 2,
    );
    painter.paint(canvas, offset);
  }

  void _paintExclusionMark(Canvas canvas, Rect rect, double cellSize) {
    final inset = cellSize * 0.28;
    final paint = Paint()
      ..color = _exclusionMarkColor
      ..strokeWidth = cellSize * 0.1
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(rect.left + inset, rect.top + inset),
      Offset(rect.right - inset, rect.bottom - inset),
      paint,
    );
    canvas.drawLine(
      Offset(rect.right - inset, rect.top + inset),
      Offset(rect.left + inset, rect.bottom - inset),
      paint,
    );
  }

  void _paintCheckmark(Canvas canvas, Rect rect, double cellSize) {
    final path = Path()
      ..moveTo(rect.left + cellSize * 0.22, rect.top + cellSize * 0.54)
      ..lineTo(rect.left + cellSize * 0.42, rect.top + cellSize * 0.72)
      ..lineTo(rect.left + cellSize * 0.76, rect.top + cellSize * 0.28);
    final outlinePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = cellSize * 0.21
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fillPaint = Paint()
      ..color = _positiveMarkerColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = cellSize * 0.13
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, outlinePaint);
    canvas.drawPath(path, fillPaint);
  }

  void _paintCircleMarker(
    Canvas canvas,
    Rect rect, {
    required double radius,
    required Color fillColor,
    required double strokeWidth,
  }) {
    canvas.drawCircle(rect.center, radius, Paint()..color = fillColor);
    canvas.drawCircle(
      rect.center,
      radius,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
  }

  void _paintWindows(Canvas canvas, double cellSize) {
    const longSide = 0.72;
    const shortSide = 0.24;
    final fillPaint = Paint()..color = Colors.white;
    final outlinePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = cellSize * 0.07;
    for (final edge in grid.windows) {
      final midpoint = edge.midpoint;
      final horizontal = edge.orientation == CellEdgeOrientation.horizontal;
      final rect = Rect.fromCenter(
        center: Offset(midpoint.column, midpoint.row) * cellSize,
        width: (horizontal ? longSide : shortSide) * cellSize,
        height: (horizontal ? shortSide : longSide) * cellSize,
      );
      final capsule = RRect.fromRectAndRadius(
        rect,
        Radius.circular(min(rect.width, rect.height) / 2),
      );
      canvas.drawRRect(capsule, fillPaint);
      canvas.drawRRect(capsule, outlinePaint);
    }
  }

  Rect _cellRect(CellPosition cell, double cellSize) => Rect.fromLTWH(
    cell.column * cellSize,
    cell.row * cellSize,
    cellSize,
    cellSize,
  );

  @override
  bool shouldRepaint(_HelpGridPainter oldDelegate) => oldDelegate.grid != grid;
}
