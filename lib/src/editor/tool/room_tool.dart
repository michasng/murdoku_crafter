part of 'editor_tool.dart';

final class RoomTool extends EditorTool {
  const RoomTool(this.roomDefinitionId);

  final int roomDefinitionId;

  @override
  bool operator ==(Object other) =>
      other is RoomTool && other.roomDefinitionId == roomDefinitionId;

  @override
  int get hashCode => roomDefinitionId.hashCode;
}
