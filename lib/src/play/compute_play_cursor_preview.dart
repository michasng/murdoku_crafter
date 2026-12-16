import '../domain/index.dart';
import '../map/index.dart';
import 'tap/index.dart';
import 'tool/index.dart';

// Only a short tap is previewed; the placement a hold would make is not shown.
CursorPreview computePlayCursorPreview({
  required PlayTool tool,
  required CellPosition position,
  required Puzzle puzzle,
  required Map<int, CellPosition> positionsByCharacterId,
  required Map<CellPosition, Set<int>> candidateCharacterIdsByPosition,
  required Set<CellPosition> manualExclusionMarks,
  required bool isSubmitted,
}) => _previewOf(
  position,
  decidePlayTap(
    tool: tool,
    position: position,
    puzzle: puzzle,
    positionsByCharacterId: positionsByCharacterId,
    candidateCharacterIdsByPosition: candidateCharacterIdsByPosition,
    manualExclusionMarks: manualExclusionMarks,
    isSubmitted: isSubmitted,
  ),
);

CursorPreview _previewOf(
  CellPosition position,
  List<PlayTapEffect> effects,
) {
  if (effects.isEmpty) return CursorPreview.none;
  final placed = <CursorPreviewVisual>{};
  final erased = <CursorPreviewVisual>{};
  for (final effect in effects) {
    switch (effect) {
      case AddCandidateMark(:final characterId):
        placed.add(CandidateInitialVisual(characterId));
      case AddExclusionMark():
        placed.add(const ExclusionIconVisual());
      case RemoveCandidateMark(:final characterId):
        erased.add(CandidateInitialVisual(characterId));
      case RemoveExclusionMark():
        erased.add(const ExclusionIconVisual());
      case RemovePlacement(:final characterId):
        erased.add(PersonTokenVisual(characterId));
    }
  }
  return CursorPreview({
    position: CellCursorPreview(placed: placed, erased: erased),
  });
}
