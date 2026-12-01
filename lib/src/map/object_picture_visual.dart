part of 'cursor_preview_visual.dart';

/// The picture of an [objectType], optionally for a specific [orientation] and
/// [partIndex] of a multi-cell object.
final class ObjectPictureVisual extends CursorPreviewVisual {
  /// Creates the visual of the object's picture.
  const ObjectPictureVisual(
    this.objectType, {
    this.orientation,
    this.partIndex,
  });

  /// The kind of object whose picture is drawn.
  final ObjectType objectType;

  /// The orientation of a multi-cell object part, if any.
  final CardinalDirection? orientation;

  /// The zero-based part index of a multi-cell object part, if any.
  final int? partIndex;

  @override
  bool operator ==(Object other) =>
      other is ObjectPictureVisual &&
      other.objectType == objectType &&
      other.orientation == orientation &&
      other.partIndex == partIndex;

  @override
  int get hashCode => Object.hash(objectType, orientation, partIndex);
}
