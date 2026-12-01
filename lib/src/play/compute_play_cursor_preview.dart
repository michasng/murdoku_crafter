import '../domain/index.dart';
import '../map/index.dart';
import 'tap/index.dart';
import 'tool/index.dart';

/// What a short tap with [tool] on the cell at [position] would add or
/// remove, as the cursor preview shows it: the candidate initial or
/// exclusion icon the tap adds, or the visuals of the marks and the
/// placement it removes; never the placement a hold would make;
/// [CursorPreview.none] when the tap would change nothing.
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
) => switch (effects) {
  [] => CursorPreview.none,
  [AddCandidateMark(:final characterId)] => CursorPreview({
    position: CellCursorPreview(placed: {CandidateInitialVisual(characterId)}),
  }),
  [AddExclusionMark()] => CursorPreview({
    position: CellCursorPreview(placed: {const ExclusionIconVisual()}),
  }),
  [RemoveCandidateMark(:final characterId)] => CursorPreview({
    position: CellCursorPreview(erased: {CandidateInitialVisual(characterId)}),
  }),
  [RemoveExclusionMark()] => CursorPreview({
    position: CellCursorPreview(erased: {const ExclusionIconVisual()}),
  }),
  [RemovePlacement(:final characterId)] => CursorPreview({
    position: CellCursorPreview(erased: {PersonTokenVisual(characterId)}),
  }),
  [RemovePlacement(:final characterId), RemoveExclusionMark()] => CursorPreview(
    {
      position: CellCursorPreview(
        erased: {PersonTokenVisual(characterId), const ExclusionIconVisual()},
      ),
    },
  ),
  _ => CursorPreview.none,
};
