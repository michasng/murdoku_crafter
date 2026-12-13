part of 'cursor_preview_visual.dart';

final class PersonTokenVisual extends CursorPreviewVisual {
  const PersonTokenVisual(this.characterId);

  final int characterId;

  @override
  bool operator ==(Object other) =>
      other is PersonTokenVisual && other.characterId == characterId;

  @override
  int get hashCode => characterId.hashCode;
}
