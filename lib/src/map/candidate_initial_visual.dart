part of 'cursor_preview_visual.dart';

final class CandidateInitialVisual extends CursorPreviewVisual {
  const CandidateInitialVisual(this.characterId);

  final int characterId;

  @override
  bool operator ==(Object other) =>
      other is CandidateInitialVisual && other.characterId == characterId;

  @override
  int get hashCode => characterId.hashCode;
}
