part of 'cursor_preview_visual.dart';

final class AreaTextureVisual extends CursorPreviewVisual {
  const AreaTextureVisual(this.areaDefinitionId);

  final int areaDefinitionId;

  @override
  bool operator ==(Object other) =>
      other is AreaTextureVisual && other.areaDefinitionId == areaDefinitionId;

  @override
  int get hashCode => areaDefinitionId.hashCode;
}
