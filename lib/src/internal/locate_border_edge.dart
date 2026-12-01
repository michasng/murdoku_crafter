import 'dart:ui';

import '../domain/index.dart';

const _placementHitZoneHalfWidthCellFraction = 0.35;
const _eraserHitZoneHalfWidthCellFraction = 0.15;

/// The nearest valid wall edge on [puzzle] within the hit zone of
/// [localPosition] (in grid-local coordinates where `(0, 0)` is the top-left of
/// cell `(0, 0)`), including just outside the map for outer walls; `null` when
/// no matching edge is within the hit zone.
///
/// When [onlyOccupied] is `true`, only edges holding a border object are
/// considered and the hit zone narrows to target border objects without
/// stealing adjacent cell interiors.
BorderEdge? locateBorderEdge(
  Offset localPosition, {
  required Puzzle puzzle,
  required double cellSizePixels,
  bool onlyOccupied = false,
}) {
  if (cellSizePixels <= 0) return null;
  final columnCoordinate = localPosition.dx / cellSizePixels;
  final rowCoordinate = localPosition.dy / cellSizePixels;

  BorderEdge? nearestEdge;
  var nearestDistance = onlyOccupied
      ? _eraserHitZoneHalfWidthCellFraction
      : _placementHitZoneHalfWidthCellFraction;

  void consider(BorderEdge edge, double distance) {
    if (distance > nearestDistance) return;
    if (onlyOccupied) {
      if (!puzzle.borderObjects.containsKey(edge)) return;
    } else if (!edge.isWallOn(puzzle)) {
      return;
    }
    if (nearestEdge == null || distance < nearestDistance) {
      nearestEdge = edge;
      nearestDistance = distance;
    }
  }

  for (final columnIndex in _spanningIndices(
    columnCoordinate,
    puzzle.columnCount,
  )) {
    for (final nextRowIndex in _boundaryIndices(
      rowCoordinate,
      puzzle.rowCount,
    )) {
      consider(
        BorderEdge.horizontal(
          columnIndex: columnIndex,
          nextRowIndex: nextRowIndex,
        ),
        (rowCoordinate - nextRowIndex).abs(),
      );
    }
  }

  for (final rowIndex in _spanningIndices(rowCoordinate, puzzle.rowCount)) {
    for (final nextColumnIndex in _boundaryIndices(
      columnCoordinate,
      puzzle.columnCount,
    )) {
      consider(
        BorderEdge.vertical(
          nextColumnIndex: nextColumnIndex,
          rowIndex: rowIndex,
        ),
        (columnCoordinate - nextColumnIndex).abs(),
      );
    }
  }

  return nearestEdge;
}

Iterable<int> _spanningIndices(double coordinate, int limit) sync* {
  final floored = coordinate.floor();
  if (floored >= 0 && floored < limit) yield floored;
  if (coordinate == floored && floored - 1 >= 0 && floored - 1 < limit) {
    yield floored - 1;
  }
}

Iterable<int> _boundaryIndices(double coordinate, int limit) sync* {
  final floored = coordinate.floor();
  if (floored >= 0 && floored <= limit) yield floored;
  if (floored + 1 >= 0 && floored + 1 <= limit) yield floored + 1;
}
