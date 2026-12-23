import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../domain/index.dart';
import 'locate_cell.dart';

final class CellStrokeTracker {
  CellPosition? _lastPointedCell;
  Offset? _lastGridPosition;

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

  // Intermediate points are sampled so that fast drags do not skip cells.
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
    const samplesPerCell = 4;
    final sampleCount = (movement.distance / cellSizePixels * samplesPerCell)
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
