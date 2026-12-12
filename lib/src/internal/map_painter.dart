import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'collect_room_border_edges.dart';
import 'room_texture_image.dart';

const _gridLineWidthCellFraction = 0.02;
const _borderLineWidthCellFraction = 0.08;
const _gridLineOpacity = 0.15;

/// Paints a map's room textures, faint grid lines and bold room borders.
class MapPainter extends CustomPainter {
  /// Creates a painter for [rooms] of [puzzle], filling each room with its
  /// image from [textureImages] or, if missing, with [fallbackFillColor],
  /// omitting the fill of [omittedRoomFillCells].
  const MapPainter({
    required this.puzzle,
    required this.rooms,
    required this.textureImages,
    required this.fallbackFillColor,
    required this.lineColor,
    this.omittedRoomFillCells = const {},
  });

  /// The puzzle whose map is painted.
  final Puzzle puzzle;

  /// The rooms of [puzzle].
  final List<Room> rooms;

  /// The rendered image of each room texture.
  final Map<RoomTexture, ui.Image> textureImages;

  /// The fill of rooms whose texture image is missing.
  final Color fallbackFillColor;

  /// The color of grid lines and room borders.
  final Color lineColor;

  /// The cells whose room fill is omitted, replaced by whatever the
  /// preview draws over them.
  final Set<CellPosition> omittedRoomFillCells;

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / puzzle.columnCount;
    _paintTextures(canvas, cellSize);
    _paintGridLines(canvas, cellSize);
    _paintRoomBorders(canvas, cellSize);
  }

  void _paintTextures(Canvas canvas, double cellSize) {
    for (final room in rooms) {
      final path = Path();
      for (final cell in room.cells) {
        if (omittedRoomFillCells.contains(cell)) continue;
        path.addRect(_cellRect(cell, cellSize));
      }
      canvas.drawPath(path, _texturePaint(room.definition.texture, cellSize));
    }
  }

  Paint _texturePaint(RoomTexture texture, double cellSize) {
    final image = roomTextureImage(textureImages, texture);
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
    for (final room in rooms) {
      for (final cell in room.cells) {
        canvas.drawRect(_cellRect(cell, cellSize), paint);
      }
    }
  }

  void _paintRoomBorders(Canvas canvas, double cellSize) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = cellSize * _borderLineWidthCellFraction
      ..strokeCap = StrokeCap.square;
    for (final (start, end) in collectRoomBorderEdges(puzzle, rooms)) {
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
        oldDelegate.omittedRoomFillCells,
        omittedRoomFillCells,
      );
}
