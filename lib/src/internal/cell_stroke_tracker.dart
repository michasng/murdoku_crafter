import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import 'locate_cell.dart';

const _samplesPerCell = 4;

/// Tracks a pointer stroke across a grid of square cells, interpolating between
/// consecutive positions and reporting each newly entered cell once in a row.
final class CellStrokeTracker {
  CellPosition? _lastPointedCell;
  Offset? _lastGridPosition;

  /// Begins a stroke at [gridPosition] and reports its cell if inside the grid.
  void start(
    Offset gridPosition, {
    required int columnCount,
    required int rowCount,
    required double cellSizePixels,
    required ValueChanged<CellPosition> onCellPointed,
  }) {
    _lastGridPosition = gridPosition;
    _pointCellAt(
      gridPosition,
      columnCount: columnCount,
      rowCount: rowCount,
      cellSizePixels: cellSizePixels,
      onCellPointed: onCellPointed,
    );
  }

  /// Continues the stroke to [gridPosition], sampling intermediate points so
  /// fast drags do not skip cells.
  void update(
    Offset gridPosition, {
    required int columnCount,
    required int rowCount,
    required double cellSizePixels,
    required ValueChanged<CellPosition> onCellPointed,
  }) {
    final start = _lastGridPosition ?? gridPosition;
    _lastGridPosition = gridPosition;
    final movement = gridPosition - start;
    final sampleCount = (movement.distance / cellSizePixels * _samplesPerCell)
        .ceil();
    for (var sample = 1; sample <= sampleCount; sample++) {
      _pointCellAt(
        start + movement * (sample / sampleCount),
        columnCount: columnCount,
        rowCount: rowCount,
        cellSizePixels: cellSizePixels,
        onCellPointed: onCellPointed,
      );
    }
  }

  /// Clears the active stroke state.
  void reset() {
    _lastPointedCell = null;
    _lastGridPosition = null;
  }

  void _pointCellAt(
    Offset gridPosition, {
    required int columnCount,
    required int rowCount,
    required double cellSizePixels,
    required ValueChanged<CellPosition> onCellPointed,
  }) {
    final cell = locateCell(
      gridPosition,
      columnCount: columnCount,
      rowCount: rowCount,
      cellSizePixels: cellSizePixels,
    );
    if (cell == _lastPointedCell) return;
    _lastPointedCell = cell;
    if (cell != null) onCellPointed(cell);
  }
}
