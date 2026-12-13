import 'border_edge_orientation.dart';
import 'cell_position.dart';
import 'puzzle.dart';

const _halfCell = 0.5;

final class BorderEdge {
  const BorderEdge.horizontal({
    required int columnIndex,
    required int nextRowIndex,
  }) : orientation = BorderEdgeOrientation.horizontal,
       column = columnIndex,
       row = nextRowIndex;

  const BorderEdge.vertical({
    required int nextColumnIndex,
    required int rowIndex,
  }) : orientation = BorderEdgeOrientation.vertical,
       column = nextColumnIndex,
       row = rowIndex;

  static List<BorderEdge> surrounding(CellPosition position) => [
    BorderEdge.horizontal(
      columnIndex: position.column,
      nextRowIndex: position.row,
    ),
    BorderEdge.horizontal(
      columnIndex: position.column,
      nextRowIndex: position.row + 1,
    ),
    BorderEdge.vertical(
      nextColumnIndex: position.column,
      rowIndex: position.row,
    ),
    BorderEdge.vertical(
      nextColumnIndex: position.column + 1,
      rowIndex: position.row,
    ),
  ];

  final BorderEdgeOrientation orientation;

  final int column;

  final int row;

  int? get alignedColumn =>
      orientation == BorderEdgeOrientation.horizontal ? column : null;

  int? get alignedRow =>
      orientation == BorderEdgeOrientation.vertical ? row : null;

  ({double column, double row}) get midpoint => switch (orientation) {
    BorderEdgeOrientation.horizontal => (
      column: column + _halfCell,
      row: row.toDouble(),
    ),
    BorderEdgeOrientation.vertical => (
      column: column.toDouble(),
      row: row + _halfCell,
    ),
  };

  bool isWithinBounds({required int columnCount, required int rowCount}) =>
      switch (orientation) {
        BorderEdgeOrientation.horizontal =>
          column >= 0 && column < columnCount && row >= 0 && row <= rowCount,
        BorderEdgeOrientation.vertical =>
          column >= 0 && column <= columnCount && row >= 0 && row < rowCount,
      };

  List<CellPosition> touchingCells(Puzzle puzzle) => [
    for (final candidate in _adjacentPositions)
      if (_isInPuzzle(candidate, puzzle)) candidate,
  ];

  bool isWallOn(Puzzle puzzle) {
    if (!isWithinBounds(
      columnCount: puzzle.columnCount,
      rowCount: puzzle.rowCount,
    )) {
      return false;
    }
    final (firstPosition, secondPosition) = _adjacentPair;
    final firstRoomId = _roomIdAt(firstPosition, puzzle);
    final secondRoomId = _roomIdAt(secondPosition, puzzle);
    return (firstRoomId != null || secondRoomId != null) &&
        firstRoomId != secondRoomId;
  }

  (CellPosition, CellPosition) get _adjacentPair => switch (orientation) {
    BorderEdgeOrientation.horizontal => (
      CellPosition(column: column, row: row - 1),
      CellPosition(column: column, row: row),
    ),
    BorderEdgeOrientation.vertical => (
      CellPosition(column: column - 1, row: row),
      CellPosition(column: column, row: row),
    ),
  };

  List<CellPosition> get _adjacentPositions {
    final (first, second) = _adjacentPair;
    return [first, second];
  }

  bool _isInPuzzle(CellPosition position, Puzzle puzzle) =>
      position.column >= 0 &&
      position.column < puzzle.columnCount &&
      position.row >= 0 &&
      position.row < puzzle.rowCount;

  int? _roomIdAt(CellPosition position, Puzzle puzzle) =>
      _isInPuzzle(position, puzzle)
      ? puzzle.cellAt(position).roomDefinitionId
      : null;

  @override
  bool operator ==(Object other) =>
      other is BorderEdge &&
      other.orientation == orientation &&
      other.column == column &&
      other.row == row;

  @override
  int get hashCode => Object.hash(orientation, column, row);

  @override
  String toString() => switch (orientation) {
    BorderEdgeOrientation.horizontal =>
      'BorderEdge.horizontal(columnIndex: $column, nextRowIndex: $row)',
    BorderEdgeOrientation.vertical =>
      'BorderEdge.vertical(nextColumnIndex: $column, rowIndex: $row)',
  };
}
