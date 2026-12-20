import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../theme/index.dart';
import 'print_horizontal_margins.dart';
import 'puzzle_sheet.dart';
import 'sketch_map_layout.dart';

const _titleGapPoints = 12.0;
const _titleFontSizePoints = 28.0;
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
        padding: const EdgeInsets.all(PrintHorizontalMargins.defaultPoints),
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
          fontFamily: pixelFontFamily,
          color: Colors.black,
          fontSize: _titleFontSizePoints,
          fontWeight: FontWeight.normal,
          height: pixelFontLineHeight,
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
  _SketchMapPainter(this.puzzle) : layout = SketchMapLayout.fromPuzzle(puzzle);

  final Puzzle puzzle;

  final SketchMapLayout layout;

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / puzzle.columnCount;
    _paintNonOccupiableCells(canvas, cellSize);
    _paintGridLines(canvas, cellSize);
    _paintRoomBorders(canvas, cellSize);
    _paintOccupiableObjects(canvas, cellSize);
    _paintWindows(canvas, cellSize);
  }

  void _paintNonOccupiableCells(Canvas canvas, double cellSize) {
    final paint = Paint()..color = _blockedFillColor;
    for (final cell in layout.nonOccupiableCells) {
      canvas.drawRect(_cellRect(cell, cellSize), paint);
    }
  }

  void _paintGridLines(Canvas canvas, double cellSize) {
    final paint = _gridPaint(cellSize);
    for (final cell in layout.roomCells) {
      canvas.drawRect(_cellRect(cell, cellSize), paint);
    }
  }

  void _paintRoomBorders(Canvas canvas, double cellSize) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = cellSize * _borderLineWidthCellFraction
      ..strokeCap = StrokeCap.square;
    for (final (start, end) in layout.roomBorderEdges) {
      canvas.drawLine(start * cellSize, end * cellSize, paint);
    }
  }

  void _paintOccupiableObjects(Canvas canvas, double cellSize) {
    final paint = _objectOutlinePaint(cellSize);
    for (final gridBounds in layout.occupiableObjectBounds) {
      final bounds = Rect.fromLTRB(
        gridBounds.left * cellSize,
        gridBounds.top * cellSize,
        gridBounds.right * cellSize,
        gridBounds.bottom * cellSize,
      );
      canvas.drawRRect(
        _roundedRect(bounds.deflate(cellSize * _occupiableInsetCellFraction)),
        paint,
      );
    }
  }

  void _paintWindows(Canvas canvas, double cellSize) {
    final fill = Paint()..color = Colors.white;
    final outline = _objectOutlinePaint(cellSize);
    for (final edge in layout.borderObjectEdges) {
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
