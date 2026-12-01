part of 'editor_tool.dart';

/// Places an object of [objectType] on cells, replacing any other object.
final class ObjectTool extends EditorTool {
  /// Creates the tool placing objects of [objectType], facing [orientation]
  /// when [objectType] is a multi-cell object.
  const ObjectTool(
    this.objectType, {
    this.orientation = ObjectType.defaultOrientation,
  });

  /// The kind of object placed.
  final ObjectType objectType;

  /// The orientation in which a multi-cell object is placed.
  final CardinalDirection orientation;

  @override
  bool operator ==(Object other) =>
      other is ObjectTool &&
      other.objectType == objectType &&
      other.orientation == orientation;

  @override
  int get hashCode => Object.hash(objectType, orientation);
}
