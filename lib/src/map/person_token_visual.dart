part of 'cursor_preview_visual.dart';

/// The token of the character with [characterId]: their avatar with their
/// initial on a badge.
final class PersonTokenVisual extends CursorPreviewVisual {
  /// Creates the visual of the person's token.
  const PersonTokenVisual(this.characterId);

  /// The ID of the character whose token is drawn.
  final int characterId;

  @override
  bool operator ==(Object other) =>
      other is PersonTokenVisual && other.characterId == characterId;

  @override
  int get hashCode => characterId.hashCode;
}
