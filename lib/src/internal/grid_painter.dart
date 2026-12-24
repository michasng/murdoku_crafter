import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'area_texture_image.dart';
import 'collect_area_edges.dart';

class GridPainter extends CustomPainter {
  const GridPainter({
    required this.puzzle,
    required this.areas,
    required this.textureImages,
    required this.fallbackFillColor,
    required this.lineColor,
    this.omittedAreaFillCells = const {},
  });

  final Puzzle puzzle;

  final List<Area> areas;

  final Map<AreaTexture, ui.Image> textureImages;

  final Color fallbackFillColor;

  final Color lineColor;

  // The preview draws over these cells, so their area fill is skipped.
  final Set<CellPosition> omittedAreaFillCells;

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / puzzle.columnCount;
    _paintTextures(canvas, cellSize);
    _paintGridLines(canvas, cellSize);
    _paintAreaEdges(canvas, cellSize);
  }

  void _paintTextures(Canvas canvas, double cellSize) {
    canvas.saveLayer(
      null,
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
    for (final area in areas) {
      final path = Path();
      for (final cell in area.cells) {
        if (omittedAreaFillCells.contains(cell)) continue;
        path.addRect(_cellRect(cell, cellSize));
      }
      canvas.drawPath(path, _texturePaint(area.definition.texture, cellSize));
    }
    canvas.restore();
  }

  Paint _texturePaint(AreaTexture texture, double cellSize) {
    final image = areaTextureImage(textureImages, texture);
    if (image == null) return Paint()..color = fallbackFillColor;
    final scale = cellSize / image.width;
    return Paint()
      ..shader = ImageShader(
        image,
        TileMode.repeated,
        TileMode.repeated,
        Matrix4.diagonal3Values(scale, scale, 1).storage,
        filterQuality: FilterQuality.none,
      );
  }

  void _paintGridLines(Canvas canvas, double cellSize) {
    final paint = Paint()
      ..color = lineColor.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = cellSize * 0.02;
    for (final area in areas) {
      for (final cell in area.cells) {
        canvas.drawRect(_cellRect(cell, cellSize), paint);
      }
    }
  }

  void _paintAreaEdges(Canvas canvas, double cellSize) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = cellSize * 0.08
      ..strokeCap = StrokeCap.square;
    for (final (start, end) in collectAreaEdges(puzzle, areas)) {
      canvas.drawLine(start * cellSize, end * cellSize, paint);
    }
  }

  Rect _cellRect(CellPosition cell, double cellSize) => Rect.fromLTWH(
    cell.column * cellSize,
    cell.row * cellSize,
    cellSize,
    cellSize,
  );

  @override
  bool shouldRepaint(GridPainter oldDelegate) =>
      oldDelegate.puzzle != puzzle ||
      oldDelegate.textureImages != textureImages ||
      oldDelegate.fallbackFillColor != fallbackFillColor ||
      oldDelegate.lineColor != lineColor ||
      !const SetEquality<CellPosition>().equals(
        oldDelegate.omittedAreaFillCells,
        omittedAreaFillCells,
      );
}
