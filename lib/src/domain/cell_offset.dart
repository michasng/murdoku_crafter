import 'cardinal_direction.dart';

/// A relative column and row offset from an object's anchor cell in its
/// default orientation.
final class CellOffset {
  /// Creates an offset of [columnDelta] columns and [rowDelta] rows.
  const CellOffset({required this.columnDelta, required this.rowDelta});

  /// Zero offset, representing the anchor cell itself.
  static const zero = CellOffset(columnDelta: 0, rowDelta: 0);

  /// The horizontal offset in columns (positive is east).
  final int columnDelta;

  /// The vertical offset in rows (positive is south).
  final int rowDelta;

  /// This offset rotated from the default south orientation to [orientation].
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
