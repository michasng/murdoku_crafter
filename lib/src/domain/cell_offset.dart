import 'cardinal_direction.dart';

final class CellOffset {
  const CellOffset({required this.columnDelta, required this.rowDelta});

  static const zero = CellOffset(columnDelta: 0, rowDelta: 0);

  final int columnDelta;

  final int rowDelta;

  CellOffset rotated(CardinalDirection orientation) => switch (orientation) {
    CardinalDirection.south => this,
    CardinalDirection.west => CellOffset(
      columnDelta: -rowDelta,
      rowDelta: columnDelta,
    ),
    CardinalDirection.north => CellOffset(
      columnDelta: -columnDelta,
      rowDelta: -rowDelta,
    ),
    CardinalDirection.east => CellOffset(
      columnDelta: rowDelta,
      rowDelta: -columnDelta,
    ),
  };

  @override
  bool operator ==(Object other) =>
      other is CellOffset &&
      other.columnDelta == columnDelta &&
      other.rowDelta == rowDelta;

  @override
  int get hashCode => Object.hash(columnDelta, rowDelta);

  @override
  String toString() => 'CellOffset($columnDelta, $rowDelta)';
}
