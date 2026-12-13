final class CellPosition {
  const CellPosition({required this.column, required this.row});

  final int column;

  final int row;

  @override
  bool operator ==(Object other) =>
      other is CellPosition && other.column == column && other.row == row;

  @override
  int get hashCode => Object.hash(column, row);

  @override
  String toString() => 'CellPosition($column, $row)';
}
