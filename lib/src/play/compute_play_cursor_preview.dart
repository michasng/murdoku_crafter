import '../domain/index.dart';
import '../grid/index.dart';
import 'tap/index.dart';
import 'tool/index.dart';

// Only a short tap is previewed; the placement a hold would make is not shown.
CursorPreview computePlayCursorPreview({
  required PlayTool tool,
  required CellPosition position,
  required Puzzle puzzle,
  required Map<int, CellPosition> positionsByPersonId,
  required Map<CellPosition, Set<int>> candidatePersonIdsByPosition,
  required Set<CellPosition> manualExclusionMarks,
  required bool isSubmitted,
}) => _previewOf(
  position,
  decidePlayTap(
    tool: tool,
    position: position,
    puzzle: puzzle,
    positionsByPersonId: positionsByPersonId,
    candidatePersonIdsByPosition: candidatePersonIdsByPosition,
    manualExclusionMarks: manualExclusionMarks,
    isSubmitted: isSubmitted,
  ),
);

CursorPreview _previewOf(CellPosition position, List<PlayTapEffect> effects) {
  if (effects.isEmpty) return CursorPreview.none;
  final placed = <CursorPreviewVisual>{};
  final erased = <CursorPreviewVisual>{};
  for (final effect in effects) {
    switch (effect) {
      case AddCandidateMark(:final personId):
        placed.add(CandidateInitialVisual(personId));
      case AddExclusionMark():
        placed.add(const ExclusionIconVisual());
      case RemoveCandidateMark(:final personId):
        erased.add(CandidateInitialVisual(personId));
      case RemoveExclusionMark():
        erased.add(const ExclusionIconVisual());
      case RemovePlacement(:final personId):
        erased.add(PersonTokenVisual(personId));
    }
  }
  return CursorPreview({
    position: CellCursorPreview(placed: placed, erased: erased),
  });
}
