import '../domain/index.dart';

final class CellEdgeCursorPreview {
  const CellEdgeCursorPreview({this.placed, this.erased});

  final ObjectType? placed;

  final ObjectType? erased;

  bool get isEmpty => placed == null && erased == null;

  @override
  bool operator ==(Object other) =>
      other is CellEdgeCursorPreview &&
      other.placed == placed &&
      other.erased == erased;

  @override
  int get hashCode => Object.hash(placed, erased);
}
