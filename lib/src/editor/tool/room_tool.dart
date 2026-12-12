part of 'editor_tool.dart';

/// Paints cells with the room definition with [roomDefinitionId].
final class RoomTool extends EditorTool {
  /// Creates the tool painting with the room definition [roomDefinitionId].
  const RoomTool(this.roomDefinitionId);

  /// The ID of the room definition cells are painted with.
  final int roomDefinitionId;

  @override
  bool operator ==(Object other) =>
      other is RoomTool && other.roomDefinitionId == roomDefinitionId;

  @override
  int get hashCode => roomDefinitionId.hashCode;
}
