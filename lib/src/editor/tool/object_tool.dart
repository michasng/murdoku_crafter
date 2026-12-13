part of 'editor_tool.dart';

final class ObjectTool extends EditorTool {
  ObjectTool(
    this.objectType, {
    ObjectVariant? variant,
    this.orientation = ObjectType.defaultOrientation,
  }) : variant = variant ?? objectType.defaultVariant;

  final ObjectType objectType;

  final ObjectVariant variant;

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
