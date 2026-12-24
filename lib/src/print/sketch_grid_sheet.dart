import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../theme/index.dart';
import 'print_horizontal_margins.dart';
import 'puzzle_sheet.dart';
import 'sketch_grid_layout.dart';

typedef SketchGridEntry = ({int ordinal, Puzzle puzzle});

class SketchGridSheet extends StatelessWidget {
  const SketchGridSheet({super.key, required this.entries})
    : assert(entries.length <= maximumEntryCount);

  static const _columnCount = 2;

  static const _rowCount = 2;

  static const maximumEntryCount = _columnCount * _rowCount;

  final List<SketchGridEntry> entries;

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
      ? _SketchGridEntryView(entry: entries[index])
      : const SizedBox.shrink();
}

class _SketchGridEntryView extends StatelessWidget {
  const _SketchGridEntryView({required this.entry});

  final SketchGridEntry entry;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 16,
    children: [
      Text(
        '${entry.ordinal}. ${entry.puzzle.name}',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: pixelFontFamily,
          color: Colors.black,
          fontSize: 24,
          fontWeight: FontWeight.normal,
          height: pixelFontLineHeight,
        ),
      ),
      Center(
        child: AspectRatio(
          aspectRatio: entry.puzzle.columnCount / entry.puzzle.rowCount,
          child: CustomPaint(painter: _SketchGridPainter(entry.puzzle)),
        ),
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 16,
        children: [
          Text('Mörder(in):'),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey, width: 1),
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

class _SketchGridPainter extends CustomPainter {
  _SketchGridPainter(this.puzzle)
    : layout = SketchGridLayout.fromPuzzle(puzzle);

  static const _blockedFillColor = Color(0xFFC8C8C8);

  final Puzzle puzzle;

  final SketchGridLayout layout;

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / puzzle.columnCount;
    _paintNonOccupiableCells(canvas, cellSize);
    _paintGridLines(canvas, cellSize);
    _paintAreaEdges(canvas, cellSize);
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
    for (final cell in layout.areaCells) {
      canvas.drawRect(_cellRect(cell, cellSize), paint);
    }
  }

  void _paintAreaEdges(Canvas canvas, double cellSize) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = cellSize * 0.08
      ..strokeCap = StrokeCap.square;
    for (final (start, end) in layout.areaEdges) {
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
      canvas.drawRRect(_roundedRect(bounds.deflate(cellSize * 0.075)), paint);
    }
  }

  void _paintWindows(Canvas canvas, double cellSize) {
    const longSide = 0.8;
    const shortSide = 0.2;
    final fill = Paint()..color = Colors.white;
    final outline = _objectOutlinePaint(cellSize);
    for (final edge in layout.edgeObjectEdges) {
      final midpoint = edge.midpoint;
      final isHorizontal = edge.orientation == CellEdgeOrientation.horizontal;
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
    Radius.circular(min(bounds.width, bounds.height) * 0.25),
  );

  Paint _gridPaint(double cellSize) => Paint()
    ..color = const Color(0xFF9E9E9E)
    ..style = PaintingStyle.stroke
    ..strokeWidth = cellSize * 0.02;

  Paint _objectOutlinePaint(double cellSize) => Paint()
    ..color = _blockedFillColor
    ..style = PaintingStyle.stroke
    ..strokeWidth = cellSize * 0.015;

  Rect _cellRect(CellPosition cell, double cellSize) => Rect.fromLTWH(
    cell.column * cellSize,
    cell.row * cellSize,
    cellSize,
    cellSize,
  );

  @override
  bool shouldRepaint(_SketchGridPainter oldDelegate) =>
      oldDelegate.puzzle != puzzle;
}
