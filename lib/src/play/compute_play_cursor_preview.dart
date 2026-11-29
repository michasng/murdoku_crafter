import '../domain/index.dart';
import '../map/index.dart';
import 'tap/index.dart';
import 'tool/index.dart';

/// What a short tap with [tool] on the cell at [position] would add or
/// remove, as the cursor preview shows it: the candidate initial or
/// exclusion icon the tap adds, or the visuals of the marks and the
/// placement it removes; never the placement a hold would make;
/// [NoCursorPreview] when the tap would change nothing.
CursorPreview computePlayCursorPreview({
  required PlayTool tool,
  required CellPosition position,
  required Puzzle puzzle,
  required Map<int, CellPosition> positionsByCharacterId,
  required Map<CellPosition, Set<int>> candidateCharacterIdsByPosition,
  required Set<CellPosition> manualExclusionMarks,
  required bool isSubmitted,
}) => _previewOf(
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

CursorPreview _previewOf(List<PlayTapEffect> effects) => switch (effects) {
  [] => const NoCursorPreview(),
  [AddCandidateMark(:final characterId)] => PlaceCursorPreview(
    CandidateInitialVisual(characterId),
  ),
  [AddExclusionMark()] => const PlaceCursorPreview(ExclusionIconVisual()),
  [RemoveCandidateMark(:final characterId)] => EraseCursorPreview({
    CandidateInitialVisual(characterId),
  }),
  [RemoveExclusionMark()] => EraseCursorPreview({const ExclusionIconVisual()}),
  [RemovePlacement(:final characterId)] => EraseCursorPreview({
    PersonTokenVisual(characterId),
  }),
  [RemovePlacement(:final characterId), RemoveExclusionMark()] =>
    EraseCursorPreview({
      PersonTokenVisual(characterId),
      const ExclusionIconVisual(),
    }),
  _ => const NoCursorPreview(),
};
