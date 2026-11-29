import '../domain/index.dart';
import '../map/index.dart';
import 'compute_would_be_edit.dart';
import 'tool/index.dart';

/// What applying [tool] at [position] on [puzzle] would add or remove, as
/// the cursor preview shows it: the visual the click adds, or the visuals
/// it removes; [NoCursorPreview] when the click would change nothing.
CursorPreview computeCursorPreview(
  Puzzle puzzle,
  EditorTool tool,
  CellPosition position,
) {
  final wouldBeEdit = computeWouldBeEdit(puzzle, tool, position);
  if (wouldBeEdit.isEmpty) return const NoCursorPreview();
  return switch (tool) {
    AreaTool(:final areaDefinitionId) => PlaceCursorPreview(
      AreaTextureVisual(areaDefinitionId),
    ),
    ObjectTool(:final objectType) => PlaceCursorPreview(
      ObjectPictureVisual(objectType),
    ),
    CharacterTool(:final characterId) => PlaceCursorPreview(
      PersonTokenVisual(characterId),
    ),
    EraserTool() => EraseCursorPreview(_removedVisuals(puzzle, wouldBeEdit)),
  };
}

Set<CursorPreviewVisual> _removedVisuals(
  Puzzle puzzle,
  Map<CellPosition, Cell> wouldBeEdit,
) => {
  for (final entry in wouldBeEdit.entries)
    ..._removedVisualsOfCell(puzzle.cellAt(entry.key), entry.value),
};

Set<CursorPreviewVisual> _removedVisualsOfCell(Cell cell, Cell wouldBeCell) => {
  if (cell.draftCharacterId case final characterId?
      when wouldBeCell.draftCharacterId == null)
    PersonTokenVisual(characterId),
  if (cell.objectType case final objectType?
      when wouldBeCell.objectType == null)
    ObjectPictureVisual(objectType),
  if (cell.areaDefinitionId case final areaDefinitionId?
      when wouldBeCell.areaDefinitionId == null)
    AreaTextureVisual(areaDefinitionId),
};
