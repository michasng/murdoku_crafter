import 'cell_edge_orientation.dart';
import 'cell_position.dart';
import 'puzzle.dart';

final class CellEdge {
  const CellEdge.horizontal({
    required int columnIndex,
    required int nextRowIndex,
  }) : orientation = CellEdgeOrientation.horizontal,
       column = columnIndex,
       row = nextRowIndex;

  const CellEdge.vertical({required int nextColumnIndex, required int rowIndex})
    : orientation = CellEdgeOrientation.vertical,
      column = nextColumnIndex,
      row = rowIndex;

  static List<CellEdge> surrounding(CellPosition position) => [
    CellEdge.horizontal(
      columnIndex: position.column,
      nextRowIndex: position.row,
    ),
    CellEdge.horizontal(
      columnIndex: position.column,
      nextRowIndex: position.row + 1,
    ),
    CellEdge.vertical(nextColumnIndex: position.column, rowIndex: position.row),
    CellEdge.vertical(
      nextColumnIndex: position.column + 1,
      rowIndex: position.row,
    ),
  ];

  final CellEdgeOrientation orientation;

  final int column;

  final int row;

  int? get alignedColumn =>
      orientation == CellEdgeOrientation.horizontal ? column : null;

  int? get alignedRow =>
      orientation == CellEdgeOrientation.vertical ? row : null;

  ({double column, double row}) get midpoint => switch (orientation) {
    CellEdgeOrientation.horizontal => (
      column: column + 0.5,
      row: row.toDouble(),
    ),
    CellEdgeOrientation.vertical => (column: column.toDouble(), row: row + 0.5),
  };

  bool isWithinBounds({required int columnCount, required int rowCount}) =>
      switch (orientation) {
        CellEdgeOrientation.horizontal =>
          column >= 0 && column < columnCount && row >= 0 && row <= rowCount,
        CellEdgeOrientation.vertical =>
          column >= 0 && column <= columnCount && row >= 0 && row < rowCount,
      };

  List<CellPosition> touchingCells(Puzzle puzzle) => [
    for (final candidate in _adjacentPositions)
      if (_isInPuzzle(candidate, puzzle)) candidate,
  ];

  bool isAreaEdgeOn(Puzzle puzzle) {
    if (!isWithinBounds(
      columnCount: puzzle.columnCount,
      rowCount: puzzle.rowCount,
    )) {
      return false;
    }
    final (firstPosition, secondPosition) = _adjacentPair;
    final firstAreaId = _areaIdAt(firstPosition, puzzle);
    final secondAreaId = _areaIdAt(secondPosition, puzzle);
    return (firstAreaId != null || secondAreaId != null) &&
        firstAreaId != secondAreaId;
  }

  (CellPosition, CellPosition) get _adjacentPair => switch (orientation) {
    CellEdgeOrientation.horizontal => (
      CellPosition(column: column, row: row - 1),
      CellPosition(column: column, row: row),
    ),
    CellEdgeOrientation.vertical => (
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

  int? _areaIdAt(CellPosition position, Puzzle puzzle) =>
      _isInPuzzle(position, puzzle)
      ? puzzle.cellAt(position).areaDefinitionId
      : null;

  @override
  bool operator ==(Object other) =>
      other is CellEdge &&
      other.orientation == orientation &&
      other.column == column &&
      other.row == row;

  @override
  int get hashCode => Object.hash(orientation, column, row);

  @override
  String toString() => switch (orientation) {
    CellEdgeOrientation.horizontal =>
      'CellEdge.horizontal(columnIndex: $column, nextRowIndex: $row)',
    CellEdgeOrientation.vertical =>
      'CellEdge.vertical(nextColumnIndex: $column, rowIndex: $row)',
  };
}
