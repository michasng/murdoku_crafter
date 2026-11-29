part of 'cursor_preview_visual.dart';

/// The texture filling the cells of the area definition with
/// [areaDefinitionId].
final class AreaTextureVisual extends CursorPreviewVisual {
  /// Creates the visual of the area's texture.
  const AreaTextureVisual(this.areaDefinitionId);

  /// The ID of the area definition whose texture is drawn.
  final int areaDefinitionId;

  @override
  bool operator ==(Object other) =>
      other is AreaTextureVisual && other.areaDefinitionId == areaDefinitionId;

  @override
  int get hashCode => areaDefinitionId.hashCode;
}
