part of 'cursor_preview_visual.dart';

final class RoomTextureVisual extends CursorPreviewVisual {
  const RoomTextureVisual(this.roomDefinitionId);

  final int roomDefinitionId;

  @override
  bool operator ==(Object other) =>
      other is RoomTextureVisual && other.roomDefinitionId == roomDefinitionId;

  @override
  int get hashCode => roomDefinitionId.hashCode;
}
