import 'dart:ui';

import '../domain/index.dart';

CellPosition? locateCell(
  Offset localPosition, {
  required int columnCount,
  required int rowCount,
  required double cellSizePixels,
}) {
  final column = (localPosition.dx / cellSizePixels).floor();
  final row = (localPosition.dy / cellSizePixels).floor();
  final isInside =
      column >= 0 && column < columnCount && row >= 0 && row < rowCount;
  return isInside ? CellPosition(column: column, row: row) : null;
}
