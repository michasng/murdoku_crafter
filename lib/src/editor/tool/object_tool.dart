part of 'editor_tool.dart';

/// Places an object of [objectType] on cells, replacing any other object.
final class ObjectTool extends EditorTool {
  /// Creates the tool placing objects of [objectType].
  const ObjectTool(this.objectType);

  /// The kind of object placed.
  final ObjectType objectType;

  @override
  bool operator ==(Object other) =>
      other is ObjectTool && other.objectType == objectType;

  @override
  int get hashCode => objectType.hashCode;
}
