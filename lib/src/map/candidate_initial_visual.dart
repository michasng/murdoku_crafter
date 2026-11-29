part of 'cursor_preview_visual.dart';

/// The initial of the character with [characterId], as their candidate
/// mark shows it.
final class CandidateInitialVisual extends CursorPreviewVisual {
  /// Creates the visual of the character's candidate initial.
  const CandidateInitialVisual(this.characterId);

  /// The ID of the character whose initial is drawn.
  final int characterId;

  @override
  bool operator ==(Object other) =>
      other is CandidateInitialVisual && other.characterId == characterId;

  @override
  int get hashCode => characterId.hashCode;
}
