import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/person_grid.dart';
import '../theme/index.dart';
import 'help_grid.dart';
import 'print_horizontal_margins.dart';
import 'puzzle_sheet.dart';

class HelpTermsSheet extends StatelessWidget {
  const HelpTermsSheet({
    super.key,
    this.horizontalMargins = PrintHorizontalMargins.defaultMargins,
  });

  final PrintHorizontalMargins horizontalMargins;

  @override
  Widget build(BuildContext context) {
    const sectionSpacingPoints = 12.0;
    const rowSpacingPoints = 8.0;
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    return SizedBox(
      width: PuzzleSheet.widthPoints,
      height: PuzzleSheet.heightPoints,
      child: ColoredBox(
        color: theme.scaffoldBackgroundColor,
        child: Padding(
          padding: horizontalMargins.toEdgeInsets(),
          child: Column(
            spacing: sectionSpacingPoints,
            children: [
              Text(
                'Begriffe',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: pixelFontFamily,
                  fontSize: 38,
                  fontWeight: FontWeight.normal,
                  height: pixelFontLineHeight,
                  color: textColor,
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: constraints.maxWidth,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: rowSpacingPoints,
                        children: [
                          for (final row in _helpTermRows)
                            _HelpTermRow(entries: row),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

typedef _HelpTerm = ({String title, String? definition, HelpGrid? grid});

typedef _HelpTermEntry = ({_HelpTerm term, int flex});

final List<List<_HelpTermEntry>> _helpTermRows = [
  [
    (
      flex: 1,
      term: (
        title: 'allein',
        definition: 'Niemand sonst war im Bereich (auch nicht das Opfer).',
        grid: HelpGrid.parse(
          areas: const ['000', '001', '011'],
          markers: const ['xxx', 'xa ', 'x  '],
        ),
      ),
    ),
    (
      flex: 1,
      term: (
        title: 'allein mit',
        definition: 'Nur die genannten Personen waren im Bereich.',
        grid: HelpGrid.parse(
          areas: const ['000', '001', '011'],
          markers: const ['xxx', 'xa ', 'b  '],
        ),
      ),
    ),
  ],
  [
    (
      flex: 1,
      term: (
        title: 'neben',
        definition:
            'Direkt darüber, darunter, links oder rechts davon **und** im '
            'selben Bereich.',
        grid: HelpGrid.parse(
          areas: const ['001', '001', '011'],
          markers: const ['xvx', 'vOx', 'xxx'],
        ),
      ),
    ),
    (
      flex: 1,
      term: (
        title: 'vor einem Fenster',
        definition: 'Beide an ein Fenster angrenzenden Felder sind »davor«.',
        grid: HelpGrid.parse(
          areas: const ['110', '110', '110'],
          markers: const ['   ', ' vv', '   '],
          windows: const [CellEdge.vertical(nextColumnIndex: 2, rowIndex: 1)],
        ),
      ),
    ),
  ],
  [
    (
      flex: 1,
      term: (
        title: 'westlich von (a)',
        definition: null,
        grid: HelpGrid.parse(
          areas: const ['001', '001', '011'],
          markers: const ['oo ', 'ooa', 'oo '],
        ),
      ),
    ),
    (
      flex: 1,
      term: (
        title: 'südöstlich von (a)',
        definition: null,
        grid: HelpGrid.parse(
          areas: const ['001', '001', '011'],
          markers: const ['a  ', ' oo', ' oo'],
        ),
      ),
    ),
    (
      flex: 1,
      term: (
        title: 'zwei Zeilen nördlich von (a)',
        definition: null,
        grid: HelpGrid.parse(
          areas: const ['001', '001', '011'],
          markers: const ['ooo', '   ', '  a'],
        ),
      ),
    ),
  ],
  [
    (
      flex: 1,
      term: (
        title: 'zweite Zeile',
        definition: null,
        grid: HelpGrid.parse(
          areas: const ['0011', '0011', '0111', '0111'],
          markers: const ['    ', 'oooo', '    ', '    '],
        ),
      ),
    ),
    (
      flex: 1,
      term: (
        title: 'erste Spalte',
        definition: null,
        grid: HelpGrid.parse(
          areas: const ['0011', '0011', '0111', '0111'],
          markers: const ['o   ', 'o   ', 'o   ', 'o   '],
        ),
      ),
    ),
    (
      flex: 1,
      term: (
        title: 'Ecke',
        definition: 'Wo zwei Ränder eines Bereichs aufeinandertreffen.',
        grid: HelpGrid.parse(
          areas: const ['000', '000', '.0.'],
          markers: const ['o o', 'o o', ' o '],
        ),
      ),
    ),
  ],
  [
    (
      flex: 3,
      term: (
        title: 'die einzige Person auf einer Schiene',
        definition:
            'Niemand sonst stand auf einer Schiene, auch nicht das Opfer. '
            '*Dasselbe gilt für alle anderen Bedingungen.*',
        grid: null,
      ),
    ),
    (
      flex: 2,
      term: (
        title: 'Bereich',
        definition: 'Jede benannte Region mit dicker Umrandung.',
        grid: null,
      ),
    ),
  ],
];

class _HelpTermRow extends StatelessWidget {
  const _HelpTermRow({required this.entries});

  final List<_HelpTermEntry> entries;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8.0,
      children: [
        for (final entry in entries)
          Expanded(
            flex: entry.flex,
            child: _HelpTermCard(term: entry.term),
          ),
      ],
    ),
  );
}

class _HelpTermCard extends StatelessWidget {
  const _HelpTermCard({required this.term});

  final _HelpTerm term;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;
    final bodyStyle = theme.textTheme.bodySmall?.copyWith(
      color: textColor,
      fontSize: 11.5,
      height: 1.25,
    );
    final definition = term.definition;
    final grid = term.grid;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(cardCornerRadiusPoints),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 6.0,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 4.0,
              children: [
                Text(
                  term.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: pixelFontFamily,
                    fontSize: 20.0,
                    fontWeight: FontWeight.normal,
                    height: pixelFontLineHeight,
                    color: textColor,
                  ),
                ),
                if (definition != null)
                  Text.rich(
                    _parseFormattedSpan(definition, bodyStyle),
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
            if (grid != null) _HelpGridView(grid: grid),
          ],
        ),
      ),
    );
  }
}

final _formattedTokenPattern = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*');

TextSpan _parseFormattedSpan(String text, TextStyle? baseStyle) {
  final children = <TextSpan>[];
  var cursor = 0;
  for (final match in _formattedTokenPattern.allMatches(text)) {
    if (match.start > cursor) {
      children.add(TextSpan(text: text.substring(cursor, match.start)));
    }
    final boldText = match.group(1);
    final italicText = match.group(2);
    if (boldText != null) {
      children.add(
        TextSpan(
          text: boldText,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      );
    } else if (italicText != null) {
      children.add(
        TextSpan(
          text: italicText,
          style: const TextStyle(fontStyle: FontStyle.italic),
        ),
      );
    }
    cursor = match.end;
  }
  if (cursor < text.length) {
    children.add(TextSpan(text: text.substring(cursor)));
  }
  return TextSpan(style: baseStyle, children: children);
}

class _HelpGridView extends StatelessWidget {
  const _HelpGridView({required this.grid});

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
