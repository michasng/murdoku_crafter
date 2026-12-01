import 'border_edge_orientation.dart';
import 'cell_position.dart';
import 'puzzle.dart';

const _halfCell = 0.5;

/// A canonical wall-edge position on a puzzle map, identifying either a
/// horizontal edge between two vertically adjacent cells or a vertical edge
/// between two horizontally adjacent cells.
final class BorderEdge {
  /// Creates a horizontal edge spanning [columnIndex] along row boundary
  /// [nextRowIndex], where `0` is the northern outer edge and `rowCount` is
  /// the southern outer edge.
  const BorderEdge.horizontal({
    required int columnIndex,
    required int nextRowIndex,
  }) : orientation = BorderEdgeOrientation.horizontal,
       column = columnIndex,
       row = nextRowIndex;

  /// Creates a vertical edge spanning [rowIndex] along column boundary
  /// [nextColumnIndex], where `0` is the western outer edge and `columnCount`
  /// is the eastern outer edge.
  const BorderEdge.vertical({
    required int nextColumnIndex,
    required int rowIndex,
  }) : orientation = BorderEdgeOrientation.vertical,
       column = nextColumnIndex,
       row = rowIndex;

  /// The four wall edges surrounding the cell at [position].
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

  /// Whether this edge runs horizontally or vertically.
  final BorderEdgeOrientation orientation;

  /// The 0-based column index (`columnIndex` when horizontal,
  /// `nextColumnIndex` when vertical).
  final int column;

  /// The 0-based row index (`nextRowIndex` when horizontal,
  /// `rowIndex` when vertical).
  final int row;

  /// The 0-based column this edge spans, or `null` if it runs vertically.
  int? get alignedColumn =>
      orientation == BorderEdgeOrientation.horizontal ? column : null;

  /// The 0-based row this edge spans, or `null` if it runs horizontally.
  int? get alignedRow =>
      orientation == BorderEdgeOrientation.vertical ? row : null;

  /// The geometric midpoint of this edge in cell-grid coordinates.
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

  /// Whether this edge lies within a map of [columnCount] by [rowCount] cells.
  bool isWithinBounds({required int columnCount, required int rowCount}) =>
      switch (orientation) {
        BorderEdgeOrientation.horizontal =>
          column >= 0 && column < columnCount && row >= 0 && row <= rowCount,
        BorderEdgeOrientation.vertical =>
          column >= 0 && column <= columnCount && row >= 0 && row < rowCount,
      };

  /// The in-bounds cells on either side of this edge on [puzzle].
  List<CellPosition> touchingCells(Puzzle puzzle) => [
    for (final candidate in _adjacentPositions)
      if (_isInPuzzle(candidate, puzzle)) candidate,
  ];

  /// Whether this edge currently separates two different areas or an area and
  /// an empty or out-of-bounds cell on [puzzle].
  bool isWallOn(Puzzle puzzle) {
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

  int? _areaIdAt(CellPosition position, Puzzle puzzle) =>
      _isInPuzzle(position, puzzle)
      ? puzzle.cellAt(position).areaDefinitionId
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
