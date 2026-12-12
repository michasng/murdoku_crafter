part of 'cursor_preview_visual.dart';

/// The texture filling the cells of the room definition with
/// [roomDefinitionId].
final class RoomTextureVisual extends CursorPreviewVisual {
  /// Creates the visual of the room's texture.
  const RoomTextureVisual(this.roomDefinitionId);

  /// The ID of the room definition whose texture is drawn.
  final int roomDefinitionId;

  @override
  bool operator ==(Object other) =>
      other is RoomTextureVisual && other.roomDefinitionId == roomDefinitionId;

  @override
  int get hashCode => roomDefinitionId.hashCode;
}
