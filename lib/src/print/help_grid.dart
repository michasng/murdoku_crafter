import 'dart:ui';

import '../domain/index.dart';

enum HelpGridArea { white, green }

enum HelpGridMarker { personA, personB, exclusion, check, dot, object }

final class HelpGrid {
  const HelpGrid._({
    required this.columnCount,
    required this.rowCount,
    required this.areas,
    required this.markers,
    required this.windows,
    required this.areaEdges,
  });

  factory HelpGrid.parse({
    required List<String> areas,
    required List<String> markers,
    List<CellEdge> windows = const [],
  }) {
    if (areas.isEmpty) {
      throw ArgumentError('Areas must not be empty');
    }
    final columnCount = areas.first.length;
    final rowCount = areas.length;
    if (columnCount == 0) {
      throw ArgumentError('Area rows must not be empty');
    }
    if (markers.length != rowCount) {
      throw ArgumentError('Markers must match area row count');
    }
    final parsedAreas = <CellPosition, HelpGridArea>{};
    final parsedMarkers = <CellPosition, HelpGridMarker>{};
    for (var row = 0; row < rowCount; row++) {
      final areaRow = areas[row];
      final markerRow = markers[row];
      if (areaRow.length != columnCount || markerRow.length != columnCount) {
        throw ArgumentError('All grid rows must have equal length');
      }
      for (var column = 0; column < columnCount; column++) {
        final position = CellPosition(column: column, row: row);
        final area = _parseArea(areaRow[column]);
        if (area != null) {
          parsedAreas[position] = area;
        }
        final marker = _parseMarker(markerRow[column]);
        if (marker != null) {
          parsedMarkers[position] = marker;
        }
      }
    }
    return HelpGrid._(
      columnCount: columnCount,
      rowCount: rowCount,
      areas: Map.unmodifiable(parsedAreas),
      markers: Map.unmodifiable(parsedMarkers),
      windows: List.unmodifiable(windows),
      areaEdges: Set.unmodifiable(_collectAreaEdges(parsedAreas)),
    );
  }

  final int columnCount;

  final int rowCount;

  final Map<CellPosition, HelpGridArea> areas;

  final Map<CellPosition, HelpGridMarker> markers;

  final List<CellEdge> windows;

  final Set<(Offset, Offset)> areaEdges;

  static HelpGridArea? _parseArea(String symbol) => switch (symbol) {
    '0' => HelpGridArea.white,
    '1' => HelpGridArea.green,
    '.' => null,
    _ => throw ArgumentError('Unknown area symbol: $symbol'),
  };

  static HelpGridMarker? _parseMarker(String symbol) => switch (symbol) {
    ' ' => null,
    'a' => HelpGridMarker.personA,
    'b' => HelpGridMarker.personB,
    'x' => HelpGridMarker.exclusion,
    'v' => HelpGridMarker.check,
    'o' => HelpGridMarker.dot,
    'O' => HelpGridMarker.object,
    _ => throw ArgumentError('Unknown marker symbol: $symbol'),
  };

  static Set<(Offset, Offset)> _collectAreaEdges(
    Map<CellPosition, HelpGridArea> areas,
  ) {
    final edges = <(Offset, Offset)>{};
    for (final MapEntry(key: cell, value: area) in areas.entries) {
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
        if (areas[neighbor] != area) {
          edges.add(edge);
        }
      }
    }
    return edges;
  }
}
