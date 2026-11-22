/// The zero-based column and row of a cell on the map.
final class CellPosition {
  /// Creates the position at [column] and [row].
  const CellPosition({required this.column, required this.row});

  /// The zero-based column index.
  final int column;

  /// The zero-based row index.
  final int row;

  @override
  bool operator ==(Object other) =>
      other is CellPosition && other.column == column && other.row == row;

  @override
  int get hashCode => Object.hash(column, row);

  @override
  String toString() => 'CellPosition($column, $row)';
}
