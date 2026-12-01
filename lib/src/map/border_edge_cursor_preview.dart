import '../domain/index.dart';

/// What a click would add or remove at one border edge, as the cursor preview
/// shows it: [placed] is drawn at half opacity on the edge, and [erased]
/// suppresses the matching solid border object and is drawn at half opacity
/// when nothing replaces it.
final class BorderEdgeCursorPreview {
  /// Creates a border-edge preview with optional [placed] and [erased] border
  /// object types.
  const BorderEdgeCursorPreview({this.placed, this.erased});

  /// The border object type the click places on this edge, if any.
  final ObjectType? placed;

  /// The border object type the click removes from this edge, if any;
  /// suppresses the solid rendering of that border object.
  final ObjectType? erased;

  /// Whether this edge has neither a placed nor an erased border object.
  bool get isEmpty => placed == null && erased == null;

  @override
  bool operator ==(Object other) =>
      other is BorderEdgeCursorPreview &&
      other.placed == placed &&
      other.erased == erased;

  @override
  int get hashCode => Object.hash(placed, erased);
}
