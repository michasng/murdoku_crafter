import 'dart:math';

import 'package:material_ui/material_ui.dart';

const _surroundingBandCount = 2;

double mapViewAspectRatio({
  required int columnCount,
  required int rowCount,
}) => (columnCount + _surroundingBandCount) / (rowCount + _surroundingBandCount);

double mapViewCellSize(
  Size available, {
  required int columnCount,
  required int rowCount,
}) => min(
  available.width / (columnCount + _surroundingBandCount),
  available.height / (rowCount + _surroundingBandCount),
);

Size mapViewContentSize(
  Size available, {
  required int columnCount,
  required int rowCount,
}) {
  final cellSize = mapViewCellSize(
    available,
    columnCount: columnCount,
    rowCount: rowCount,
  );
  return Size(
    cellSize * (columnCount + _surroundingBandCount),
    cellSize * (rowCount + _surroundingBandCount),
  );
}
