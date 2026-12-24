part of 'cursor_preview_visual.dart';

final class CandidateInitialVisual extends CursorPreviewVisual {
  const CandidateInitialVisual(this.personId);

  final int personId;

  @override
  bool operator ==(Object other) =>
      other is CandidateInitialVisual && other.personId == personId;

  @override
  int get hashCode => personId.hashCode;
}
