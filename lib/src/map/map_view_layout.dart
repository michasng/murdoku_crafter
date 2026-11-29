import 'dart:math';

import 'package:material_ui/material_ui.dart';

const _surroundingBandCount = 2;

/// The side of one square cell of a map of [columnCount] by [rowCount]
/// cells whose surrounding number bands fit into [available].
double mapViewCellSize(
  Size available, {
  required int columnCount,
  required int rowCount,
}) => min(
  available.width / (columnCount + _surroundingBandCount),
  available.height / (rowCount + _surroundingBandCount),
);

/// The size a map of [columnCount] by [rowCount] cells takes up with its
/// surrounding number bands when it fits into [available].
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
