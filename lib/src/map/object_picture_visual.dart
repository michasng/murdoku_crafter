part of 'cursor_preview_visual.dart';

/// The picture of an [objectType].
final class ObjectPictureVisual extends CursorPreviewVisual {
  /// Creates the visual of the object's picture.
  const ObjectPictureVisual(this.objectType);

  /// The kind of object whose picture is drawn.
  final ObjectType objectType;

  @override
  bool operator ==(Object other) =>
      other is ObjectPictureVisual && other.objectType == objectType;

  @override
  int get hashCode => objectType.hashCode;
}
