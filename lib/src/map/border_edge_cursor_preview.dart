import '../domain/index.dart';

final class BorderEdgeCursorPreview {
  const BorderEdgeCursorPreview({this.placed, this.erased});

  final ObjectType? placed;

  final ObjectType? erased;

  bool get isEmpty => placed == null && erased == null;

  @override
  bool operator ==(Object other) =>
      other is BorderEdgeCursorPreview &&
      other.placed == placed &&
      other.erased == erased;

  @override
  int get hashCode => Object.hash(placed, erased);
}
