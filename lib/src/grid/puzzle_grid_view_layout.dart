import 'dart:math';

import 'package:material_ui/material_ui.dart';

// A symmetric view mirrors the number bands with empty ones, centering the map.
int _bandCount(bool symmetric) => symmetric ? 2 : 1;

double gridViewAspectRatio({
  required int columnCount,
  required int rowCount,
  bool symmetric = true,
}) =>
    (columnCount + _bandCount(symmetric)) / (rowCount + _bandCount(symmetric));

double gridViewCellSize(
  Size available, {
  required int columnCount,
  required int rowCount,
  bool symmetric = true,
}) => min(
  available.width / (columnCount + _bandCount(symmetric)),
  available.height / (rowCount + _bandCount(symmetric)),
);

Size gridViewContentSize(
  Size available, {
  required int columnCount,
  required int rowCount,
  bool symmetric = true,
}) {
  final cellSize = gridViewCellSize(
    available,
    columnCount: columnCount,
    rowCount: rowCount,
    symmetric: symmetric,
  );
  return Size(
    cellSize * (columnCount + _bandCount(symmetric)),
    cellSize * (rowCount + _bandCount(symmetric)),
  );
}
