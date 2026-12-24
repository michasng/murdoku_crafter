import 'dart:math';

import 'package:material_ui/material_ui.dart';

const _surroundingBandCount = 2;

double gridViewAspectRatio({required int columnCount, required int rowCount}) =>
    (columnCount + _surroundingBandCount) / (rowCount + _surroundingBandCount);

double gridViewCellSize(
  Size available, {
  required int columnCount,
  required int rowCount,
}) => min(
  available.width / (columnCount + _surroundingBandCount),
  available.height / (rowCount + _surroundingBandCount),
);

Size gridViewContentSize(
  Size available, {
  required int columnCount,
  required int rowCount,
}) {
  final cellSize = gridViewCellSize(
    available,
    columnCount: columnCount,
    rowCount: rowCount,
  );
  return Size(
    cellSize * (columnCount + _surroundingBandCount),
    cellSize * (rowCount + _surroundingBandCount),
  );
}
