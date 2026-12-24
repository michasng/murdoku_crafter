part of 'cursor_preview_visual.dart';

final class ObjectPictureVisual extends CursorPreviewVisual {
  const ObjectPictureVisual(
    this.objectType, {
    this.variant,
    this.orientation,
    this.partIndex,
  });

  final ObjectType objectType;

  final ObjectVariant? variant;

  final CardinalDirection? orientation;

  final int? partIndex;

  @override
  bool operator ==(Object other) =>
      other is ObjectPictureVisual &&
      other.objectType == objectType &&
      other.variant == variant &&
      other.orientation == orientation &&
      other.partIndex == partIndex;

  @override
  int get hashCode => Object.hash(objectType, variant, orientation, partIndex);
}
