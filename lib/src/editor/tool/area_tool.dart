part of 'editor_tool.dart';

final class AreaTool extends EditorTool {
  const AreaTool(this.areaDefinitionId);

  final int areaDefinitionId;

  @override
  bool operator ==(Object other) =>
      other is AreaTool && other.areaDefinitionId == areaDefinitionId;

  @override
  int get hashCode => areaDefinitionId.hashCode;
}
