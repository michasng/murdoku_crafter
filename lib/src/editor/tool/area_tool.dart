part of 'editor_tool.dart';

/// Paints cells with the area definition with [areaDefinitionId].
final class AreaTool extends EditorTool {
  /// Creates the tool painting with the area definition [areaDefinitionId].
  const AreaTool(this.areaDefinitionId);

  /// The ID of the area definition cells are painted with.
  final int areaDefinitionId;

  @override
  bool operator ==(Object other) =>
      other is AreaTool && other.areaDefinitionId == areaDefinitionId;

  @override
  int get hashCode => areaDefinitionId.hashCode;
}
