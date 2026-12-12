part of 'editor_tool.dart';

/// Places an object of [objectType] on cells, replacing any other object.
final class ObjectTool extends EditorTool {
  /// Creates the tool placing objects of [objectType] as [variant] (by
  /// default the type's first), facing [orientation] when [objectType] is a
  /// multi-cell object.
  ObjectTool(
    this.objectType, {
    ObjectVariant? variant,
    this.orientation = ObjectType.defaultOrientation,
  }) : variant = variant ?? objectType.defaultVariant;

  /// The kind of object placed.
  final ObjectType objectType;

  /// The appearance of the placed object.
  final ObjectVariant variant;

  /// The orientation in which a multi-cell object is placed.
  final CardinalDirection orientation;

  @override
  bool operator ==(Object other) =>
      other is ObjectTool &&
      other.objectType == objectType &&
      other.variant == variant &&
      other.orientation == orientation;

  @override
  int get hashCode => Object.hash(objectType, variant, orientation);
}
