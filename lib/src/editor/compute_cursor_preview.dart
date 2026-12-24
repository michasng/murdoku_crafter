import '../domain/index.dart';
import '../grid/index.dart';
import 'compute_would_be_edit.dart';
import 'tool/index.dart';

CursorPreview computeCursorPreview(
  Puzzle puzzle,
  EditorTool tool,
  CellPosition position,
) {
  final wouldBeEdit = computeWouldBeEdit(puzzle, tool, position);
  if (wouldBeEdit.isEmpty) return CursorPreview.none;
  return CursorPreview({
    for (final MapEntry(key: cellPosition, value: wouldBeCell)
        in wouldBeEdit.entries)
      cellPosition: _cellPreview(
        tool,
        puzzle.cellAt(cellPosition),
        wouldBeCell,
      ),
  });
}

CellCursorPreview _cellPreview(EditorTool tool, Cell cell, Cell wouldBeCell) =>
    CellCursorPreview(
      placed: _placedVisualsOfCell(tool, cell, wouldBeCell),
      erased: _removedVisualsOfCell(cell, wouldBeCell),
    );

Set<CursorPreviewVisual> _placedVisualsOfCell(
  EditorTool tool,
  Cell cell,
  Cell wouldBeCell,
) => switch (tool) {
  AreaTool(:final areaDefinitionId) => {
    if (wouldBeCell.areaDefinitionId == areaDefinitionId &&
        cell.areaDefinitionId != areaDefinitionId)
      AreaTextureVisual(areaDefinitionId),
  },
  ObjectTool(:final objectType) => {
    if (wouldBeCell.objectType == objectType)
      ObjectPictureVisual(
        objectType,
        variant: wouldBeCell.objectVariant,
        orientation: wouldBeCell.objectOrientation,
        partIndex: wouldBeCell.objectPartIndex,
      ),
  },
  EraserTool() => const {},
};

Set<CursorPreviewVisual> _removedVisualsOfCell(Cell cell, Cell wouldBeCell) => {
  if (cell.objectType case final objectType?
      when _isObjectRemoved(cell, wouldBeCell))
    ObjectPictureVisual(
      objectType,
      variant: cell.objectVariant,
      orientation: cell.objectOrientation,
      partIndex: cell.objectPartIndex,
    ),
  if (cell.areaDefinitionId case final areaDefinitionId?
      when wouldBeCell.areaDefinitionId == null)
    AreaTextureVisual(areaDefinitionId),
};

bool _isObjectRemoved(Cell cell, Cell wouldBeCell) {
  final objectType = cell.objectType;
  if (objectType == null) return false;
  if (wouldBeCell.objectType == null) return true;
  if (!(cell.resolvedObjectVariant?.isMultiCell ?? false)) return false;
  return wouldBeCell.objectType != objectType ||
      wouldBeCell.resolvedObjectVariant != cell.resolvedObjectVariant ||
      wouldBeCell.objectOrientation != cell.objectOrientation ||
      wouldBeCell.objectPartIndex != cell.objectPartIndex;
}
