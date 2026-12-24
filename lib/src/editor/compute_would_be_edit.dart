import 'package:collection/collection.dart';

import '../domain/index.dart';
import 'normalize_area_ids.dart';
import 'tool/index.dart';

enum ObjectStrokeMode { place, erase }

Map<CellPosition, Cell> computeWouldBeEdit(
  Puzzle puzzle,
  EditorTool tool,
  CellPosition position, {
  ObjectStrokeMode? objectStrokeMode,
}) {
  final wouldBeEdit = _computeToolEdit(
    puzzle,
    tool,
    position,
    objectStrokeMode: objectStrokeMode,
  );
  if (_wouldBreakReferencedArea(puzzle, wouldBeEdit)) return const {};
  return wouldBeEdit;
}

// Clues point to areas by id, so a referenced area must stay one area and keep
// at least one cell.
bool _wouldBreakReferencedArea(
  Puzzle puzzle,
  Map<CellPosition, Cell> wouldBeEdit,
) {
  if (wouldBeEdit.isEmpty) return false;
  final referencedAreaIds = {
    for (final person in puzzle.persons) ...person.clue.referencedAreaIds,
  };
  if (referencedAreaIds.isEmpty) return false;
  final editedPuzzle = normalizeAreaIds(
    puzzle.copyWith(
      cells: [
        for (final position in puzzle.positions)
          wouldBeEdit[position] ?? puzzle.cellAt(position),
      ],
    ),
  );
  return _losesReferencedArea(editedPuzzle, referencedAreaIds) ||
      _reassignsReferencedArea(puzzle, editedPuzzle, referencedAreaIds);
}

bool _losesReferencedArea(Puzzle editedPuzzle, Set<int> referencedAreaIds) {
  final remainingAreaIds = {
    for (final position in editedPuzzle.positions)
      editedPuzzle.cellAt(position).areaId,
  };
  return !remainingAreaIds.containsAll(referencedAreaIds);
}

// A cell keeping its area definition but switching between area ids means the
// edit split or merged an area involving a referenced id.
bool _reassignsReferencedArea(
  Puzzle puzzle,
  Puzzle editedPuzzle,
  Set<int> referencedAreaIds,
) => puzzle.positions.any((position) {
  final cell = puzzle.cellAt(position);
  final editedCell = editedPuzzle.cellAt(position);
  final keptDefinition =
      cell.areaDefinitionId != null &&
      cell.areaDefinitionId == editedCell.areaDefinitionId;
  return keptDefinition &&
      cell.areaId != editedCell.areaId &&
      (referencedAreaIds.contains(cell.areaId) ||
          referencedAreaIds.contains(editedCell.areaId));
});

Map<CellPosition, Cell> _computeToolEdit(
  Puzzle puzzle,
  EditorTool tool,
  CellPosition position, {
  ObjectStrokeMode? objectStrokeMode,
}) => _changedCells(puzzle, switch (tool) {
  AreaTool(:final areaDefinitionId) => _wouldBeCellsAfterPaintingArea(
    puzzle,
    position,
    areaDefinitionId,
  ),
  ObjectTool(:final objectType, :final variant, :final orientation) =>
    _wouldBeCellsAfterPlacingObject(
      puzzle,
      position,
      objectType,
      variant,
      orientation,
      objectStrokeMode: objectStrokeMode,
    ),
  EraserTool() => _wouldBeCellsAfterErasing(puzzle, position),
});

Map<CellPosition, Cell> _changedCells(
  Puzzle puzzle,
  Map<CellPosition, Cell> wouldBeCellsByPosition,
) => {
  for (final entry in wouldBeCellsByPosition.entries)
    if (entry.value != puzzle.cellAt(entry.key)) entry.key: entry.value,
};

Map<CellPosition, Cell> _wouldBeCellsAfterPaintingArea(
  Puzzle puzzle,
  CellPosition position,
  int areaDefinitionId,
) {
  final cell = puzzle.cellAt(position);
  if (cell.areaDefinitionId == areaDefinitionId) return const {};
  if (objectInstancePositions(puzzle, position).length > 1) return const {};
  final areaId = _areaIdForPainting(puzzle, position, areaDefinitionId);
  final paintedCell = Cell(areaDefinitionId: areaDefinitionId, areaId: areaId);
  if (_wouldRemoveAreaEdgeWithEdgeObject(puzzle, position, paintedCell)) {
    return const {};
  }
  return {
    position: cell.copyWith(
      areaDefinitionId: () => areaDefinitionId,
      areaId: () => areaId,
    ),
  };
}

Map<CellPosition, Cell> _wouldBeCellsAfterPlacingObject(
  Puzzle puzzle,
  CellPosition position,
  ObjectType objectType,
  ObjectVariant variant,
  CardinalDirection orientation, {
  ObjectStrokeMode? objectStrokeMode,
}) {
  if (objectType.isEdgeObject) return const {};
  final cell = puzzle.cellAt(position);
  if (cell.isEmpty) return const {};
  final matchesExisting = _hasSameObject(
    cell,
    objectType,
    variant,
    orientation,
  );
  if (objectStrokeMode == ObjectStrokeMode.erase) {
    return matchesExisting
        ? _erasedObjectInstanceAt(puzzle, position)
        : const {};
  }
  if (matchesExisting) {
    return objectStrokeMode == ObjectStrokeMode.place
        ? const {}
        : _erasedObjectInstanceAt(puzzle, position);
  }
  if (!variant.isMultiCell) {
    return {
      ..._clearedMultiCellObjectsAt(puzzle, [position]),
      position: _cellWithoutObject(cell).copyWith(
        objectType: () => objectType,
        objectVariant: () => objectType.storedVariant(variant),
      ),
    };
  }
  final footprint = objectFootprintPositions(variant, position, orientation);
  for (final partPosition in footprint) {
    if (!puzzle.contains(partPosition)) return const {};
    final partCell = puzzle.cellAt(partPosition);
    if (partCell.isEmpty ||
        partCell.areaDefinitionId != cell.areaDefinitionId) {
      return const {};
    }
  }
  return {
    ..._clearedMultiCellObjectsAt(puzzle, footprint),
    for (final (partIndex, partPosition) in footprint.indexed)
      partPosition: _cellWithoutObject(puzzle.cellAt(partPosition)).copyWith(
        objectType: () => objectType,
        objectVariant: () => objectType.storedVariant(variant),
        objectOrientation: () => orientation,
        objectPartIndex: () => partIndex,
      ),
  };
}

bool _hasSameObject(
  Cell cell,
  ObjectType objectType,
  ObjectVariant variant,
  CardinalDirection orientation,
) =>
    cell.objectType == objectType &&
    cell.resolvedObjectVariant == variant &&
    (!variant.isMultiCell || cell.objectOrientation == orientation);

Map<CellPosition, Cell> _erasedObjectInstanceAt(
  Puzzle puzzle,
  CellPosition position,
) => {
  for (final instancePosition in objectInstancePositions(puzzle, position))
    instancePosition: _cellWithoutObject(puzzle.cellAt(instancePosition)),
};

Map<CellPosition, Cell> _clearedMultiCellObjectsAt(
  Puzzle puzzle,
  Iterable<CellPosition> positions,
) => {
  for (final position in positions)
    if (puzzle.cellAt(position).resolvedObjectVariant?.isMultiCell ?? false)
      for (final instancePosition in objectInstancePositions(puzzle, position))
        instancePosition: _cellWithoutObject(puzzle.cellAt(instancePosition)),
};

Map<CellPosition, Cell> _wouldBeCellsAfterErasing(
  Puzzle puzzle,
  CellPosition position,
) {
  final cell = puzzle.cellAt(position);
  if (cell.objectType != null) {
    return {
      for (final instancePosition in objectInstancePositions(puzzle, position))
        instancePosition: _cellWithoutObject(puzzle.cellAt(instancePosition)),
    };
  }
  if (cell.isEmpty) return const {};
  if (_wouldRemoveAreaEdgeWithEdgeObject(puzzle, position, Cell.empty)) {
    return const {};
  }
  return {position: Cell.empty};
}

bool _wouldRemoveAreaEdgeWithEdgeObject(
  Puzzle puzzle,
  CellPosition position,
  Cell candidateCell,
) {
  if (puzzle.edgeObjects.isEmpty) return false;
  final occupiedTouchingEdges = [
    for (final edge in CellEdge.surrounding(position))
      if (puzzle.edgeObjects.containsKey(edge)) edge,
  ];
  if (occupiedTouchingEdges.isEmpty) return false;
  final candidatePuzzle = puzzle.withCellAt(position, candidateCell);
  return occupiedTouchingEdges.any(
    (edge) => !edge.isAreaEdgeOn(candidatePuzzle),
  );
}

Cell _cellWithoutObject(Cell cell) => cell.copyWith(
  objectType: () => null,
  objectVariant: () => null,
  objectOrientation: () => null,
  objectPartIndex: () => null,
);

int _areaIdForPainting(
  Puzzle puzzle,
  CellPosition position,
  int areaDefinitionId,
) {
  final neighboringAreaId = puzzle
      .neighborsOf(position)
      .map(puzzle.cellAt)
      .where((cell) => cell.areaDefinitionId == areaDefinitionId)
      .map((cell) => cell.areaId)
      .firstOrNull;
  return neighboringAreaId ?? puzzle.nextAreaId;
}
