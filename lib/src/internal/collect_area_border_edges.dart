import 'dart:ui';

import '../domain/index.dart';

/// The cell edges, in cell units from the map's top-left corner, that lie
/// between different areas or between an area and the outside of the map.
Set<(Offset, Offset)> collectAreaBorderEdges(Puzzle puzzle, List<Area> areas) {
  final areaByCell = {
    for (final area in areas)
      for (final cell in area.cells) cell: area,
  };
  final edges = <(Offset, Offset)>{};
  for (final MapEntry(key: cell, value: area) in areaByCell.entries) {
    final left = cell.column.toDouble();
    final top = cell.row.toDouble();
    final right = left + 1;
    final bottom = top + 1;
    final sides = [
      (cell.column - 1, cell.row, (Offset(left, top), Offset(left, bottom))),
      (cell.column + 1, cell.row, (Offset(right, top), Offset(right, bottom))),
      (cell.column, cell.row - 1, (Offset(left, top), Offset(right, top))),
      (
        cell.column,
        cell.row + 1,
        (Offset(left, bottom), Offset(right, bottom)),
      ),
    ];
    for (final (column, row, edge) in sides) {
      final neighbor = CellPosition(column: column, row: row);
      if (!identical(areaByCell[neighbor], area)) edges.add(edge);
    }
  }
  return edges;
}
