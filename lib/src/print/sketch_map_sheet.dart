import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/collect_room_border_edges.dart';
import 'puzzle_sheet.dart';

const _marginPoints = 42.5;
const _titleGapPoints = 12.0;
const _titleFontSize = 20.0;
const _columnCount = 2;
const _rowCount = 2;
const _gridLineWidthCellFraction = 0.02;
const _objectOutlineWidthCellFraction = 0.015;
const _borderLineWidthCellFraction = 0.08;
const _windowLongSideCellFraction = 0.8;
const _windowShortSideCellFraction = 0.2;
const _occupiableInsetCellFraction = 0.075;
const _cornerRadiusShortSideFraction = 0.25;
const _gridLineColor = Color(0xFF9E9E9E);
const _blockedFillColor = Color(0xFFC8C8C8);

typedef SketchMapEntry = ({int ordinal, Puzzle puzzle});

class SketchMapSheet extends StatelessWidget {
  const SketchMapSheet({super.key, required this.entries})
    : assert(entries.length <= maximumEntryCount);

  static const maximumEntryCount = _columnCount * _rowCount;

  final List<SketchMapEntry> entries;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: PuzzleSheet.widthPoints,
    height: PuzzleSheet.heightPoints,
    child: ColoredBox(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(_marginPoints),
        child: Column(
          spacing: 8,
          children: [
            for (var row = 0; row < _rowCount; row++)
              Expanded(
                child: Row(
                  spacing: 8,
                  children: [
                    for (var column = 0; column < _columnCount; column++)
                      Expanded(child: _slot(row * _columnCount + column)),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _slot(int index) => index < entries.length
      ? _SketchMapEntryView(entry: entries[index])
      : const SizedBox.shrink();
}

class _SketchMapEntryView extends StatelessWidget {
  const _SketchMapEntryView({required this.entry});

  final SketchMapEntry entry;

  @override
  Widget build(BuildContext context) => Column(
    spacing: _titleGapPoints,
    children: [
      Text(
        '${entry.ordinal}. ${entry.puzzle.name}',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.black,
          fontSize: _titleFontSize,
          fontWeight: FontWeight.bold,
        ),
      ),
      Expanded(
        child: Center(
          child: AspectRatio(
            aspectRatio: entry.puzzle.columnCount / entry.puzzle.rowCount,
            child: CustomPaint(painter: _SketchMapPainter(entry.puzzle)),
          ),
        ),
      ),
    ],
  );
}

class _SketchMapPainter extends CustomPainter {
  _SketchMapPainter(this.puzzle) : rooms = computeRooms(puzzle);

  final Puzzle puzzle;

  final List<Room> rooms;

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / puzzle.columnCount;
    _paintBlockedCells(canvas, cellSize);
    _paintGridLines(canvas, cellSize);
    _paintRoomBorders(canvas, cellSize);
    _paintOccupiableObjects(canvas, cellSize);
    _paintWindows(canvas, cellSize);
  }

  void _paintBlockedCells(Canvas canvas, double cellSize) {
    final paint = Paint()..color = _blockedFillColor;
    for (final position in puzzle.positions) {
      final objectType = puzzle.cellAt(position).objectType;
      if (objectType == null || objectType.isOccupiable) continue;
      canvas.drawRect(_cellRect(position, cellSize), paint);
    }
  }

  void _paintGridLines(Canvas canvas, double cellSize) {
    final paint = _gridPaint(cellSize);
    for (final room in rooms) {
      for (final cell in room.cells) {
        canvas.drawRect(_cellRect(cell, cellSize), paint);
      }
    }
  }

  void _paintRoomBorders(Canvas canvas, double cellSize) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = cellSize * _borderLineWidthCellFraction
      ..strokeCap = StrokeCap.square;
    for (final (start, end) in collectRoomBorderEdges(puzzle, rooms)) {
      canvas.drawLine(start * cellSize, end * cellSize, paint);
    }
  }

  void _paintOccupiableObjects(Canvas canvas, double cellSize) {
    final paint = _objectOutlinePaint(cellSize);
    final visited = <CellPosition>{};
    for (final position in puzzle.positions) {
      if (visited.contains(position)) continue;
      if (puzzle.cellAt(position).objectType?.isOccupiable != true) continue;
      final footprint = objectInstancePositions(puzzle, position);
      visited.addAll(footprint);
      final bounds = footprint
          .map((cell) => _cellRect(cell, cellSize))
          .reduce((combined, rect) => combined.expandToInclude(rect));
      canvas.drawRRect(
        _roundedRect(bounds.deflate(cellSize * _occupiableInsetCellFraction)),
        paint,
      );
    }
  }

  void _paintWindows(Canvas canvas, double cellSize) {
    final fill = Paint()..color = Colors.white;
    final outline = _objectOutlinePaint(cellSize);
    for (final MapEntry(key: edge, value: objectType)
        in puzzle.borderObjects.entries) {
      if (!objectType.isBorderObject) continue;
      final midpoint = edge.midpoint;
      const longSide = _windowLongSideCellFraction;
      const shortSide = _windowShortSideCellFraction;
      final isHorizontal = edge.orientation == BorderEdgeOrientation.horizontal;
      final windowRect = Rect.fromCenter(
        center: Offset(midpoint.column, midpoint.row) * cellSize,
        width: (isHorizontal ? longSide : shortSide) * cellSize,
        height: (isHorizontal ? shortSide : longSide) * cellSize,
      );
      canvas.drawRRect(_roundedRect(windowRect), fill);
      canvas.drawRRect(_roundedRect(windowRect), outline);
    }
  }

  RRect _roundedRect(Rect bounds) => RRect.fromRectAndRadius(
    bounds,
    Radius.circular(
      min(bounds.width, bounds.height) * _cornerRadiusShortSideFraction,
    ),
  );

  Paint _gridPaint(double cellSize) => Paint()
    ..color = _gridLineColor
    ..style = PaintingStyle.stroke
    ..strokeWidth = cellSize * _gridLineWidthCellFraction;

  Paint _objectOutlinePaint(double cellSize) => Paint()
    ..color = _blockedFillColor
    ..style = PaintingStyle.stroke
    ..strokeWidth = cellSize * _objectOutlineWidthCellFraction;

  Rect _cellRect(CellPosition cell, double cellSize) => Rect.fromLTWH(
    cell.column * cellSize,
    cell.row * cellSize,
    cellSize,
    cellSize,
  );

  @override
  bool shouldRepaint(_SketchMapPainter oldDelegate) =>
      oldDelegate.puzzle != puzzle;
}
