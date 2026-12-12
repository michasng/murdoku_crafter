import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'collect_area_border_edges.dart';

const _gridLineWidthCellFraction = 0.02;
const _borderLineWidthCellFraction = 0.08;
const _gridLineOpacity = 0.15;

/// Paints a map's area textures, faint grid lines and bold area borders.
class MapPainter extends CustomPainter {
  /// Creates a painter for [areas] of [puzzle], filling each area with its
  /// image from [textureImages] or, if missing, with [fallbackFillColor],
  /// omitting the fill of [omittedAreaFillCells].
  const MapPainter({
    required this.puzzle,
    required this.areas,
    required this.textureImages,
    required this.fallbackFillColor,
    required this.lineColor,
    this.omittedAreaFillCells = const {},
  });

  /// The puzzle whose map is painted.
  final Puzzle puzzle;

  /// The areas of [puzzle].
  final List<Area> areas;

  /// The rendered image of each area texture.
  final Map<AreaTexture, ui.Image> textureImages;

  /// The fill of areas whose texture image is missing.
  final Color fallbackFillColor;

  /// The color of grid lines and area borders.
  final Color lineColor;

  /// The cells whose area fill is omitted, replaced by whatever the
  /// preview draws over them.
  final Set<CellPosition> omittedAreaFillCells;

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / puzzle.columnCount;
    _paintTextures(canvas, cellSize);
    _paintGridLines(canvas, cellSize);
    _paintAreaBorders(canvas, cellSize);
  }

  void _paintTextures(Canvas canvas, double cellSize) {
    for (final area in areas) {
      final path = Path();
      for (final cell in area.cells) {
        if (omittedAreaFillCells.contains(cell)) continue;
        path.addRect(_cellRect(cell, cellSize));
      }
      canvas.drawPath(path, _texturePaint(area.definition.texture, cellSize));
    }
  }

  Paint _texturePaint(AreaTexture texture, double cellSize) {
    final image = textureImages[texture];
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
      ..color = lineColor.withValues(alpha: _gridLineOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = cellSize * _gridLineWidthCellFraction;
    for (final area in areas) {
      for (final cell in area.cells) {
        canvas.drawRect(_cellRect(cell, cellSize), paint);
      }
    }
  }

  void _paintAreaBorders(Canvas canvas, double cellSize) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = cellSize * _borderLineWidthCellFraction
      ..strokeCap = StrokeCap.square;
    for (final (start, end) in collectAreaBorderEdges(puzzle, areas)) {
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
  bool shouldRepaint(MapPainter oldDelegate) =>
      oldDelegate.puzzle != puzzle ||
      oldDelegate.textureImages != textureImages ||
      oldDelegate.fallbackFillColor != fallbackFillColor ||
      oldDelegate.lineColor != lineColor ||
      !const SetEquality<CellPosition>().equals(
        oldDelegate.omittedAreaFillCells,
        omittedAreaFillCells,
      );
}
