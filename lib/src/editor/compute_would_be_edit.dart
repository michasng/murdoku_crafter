import 'package:collection/collection.dart';

import '../domain/index.dart';
import 'tool/index.dart';

/// Computes what applying [tool] at [position] on [puzzle] would change: the
/// would-be cells of every cell the edit would change, by position. Empty
/// when the click would change nothing — a no-op or a refused placement.
Map<CellPosition, Cell> computeWouldBeEdit(
  Puzzle puzzle,
  EditorTool tool,
  CellPosition position,
) => _changedCells(puzzle, switch (tool) {
  AreaTool(:final areaDefinitionId) => _wouldBeCellsAfterPaintingArea(
    puzzle,
    position,
    areaDefinitionId,
  ),
  ObjectTool(:final objectType, :final orientation) =>
    _wouldBeCellsAfterPlacingObject(puzzle, position, objectType, orientation),
  CharacterTool(:final characterId) => _wouldBeCellsAfterPlacingCharacter(
    puzzle,
    position,
    characterId,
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
  if (_wouldRemoveWallWithBorderObject(puzzle, position, areaDefinitionId)) {
    return const {};
  }
  return {
    position: Cell(
      areaDefinitionId: areaDefinitionId,
      objectType: cell.objectType,
      objectOrientation: cell.objectOrientation,
      objectPartIndex: cell.objectPartIndex,
      draftCharacterId: cell.draftCharacterId,
    ),
  };
}

Map<CellPosition, Cell> _wouldBeCellsAfterPlacingObject(
  Puzzle puzzle,
  CellPosition position,
  ObjectType objectType,
  CardinalDirection orientation,
) {
  if (objectType.isBorderObject) return const {};
  if (!objectType.isMultiCell) {
    final cell = puzzle.cellAt(position);
    final isRefused =
        cell.isEmpty ||
        (cell.draftCharacterId != null && !objectType.isOccupiable);
    if (isRefused) return const {};
    return {
      ..._clearedMultiCellObjectsAt(puzzle, [position]),
      position: Cell(
        areaDefinitionId: cell.areaDefinitionId,
        objectType: objectType,
        draftCharacterId: cell.draftCharacterId,
      ),
    };
  }
  final footprint = objectFootprintPositions(objectType, position, orientation);
  final anchorCell = puzzle.cellAt(position);
  if (anchorCell.isEmpty) return const {};
  for (final partPosition in footprint) {
    if (!_isOnMap(puzzle, partPosition)) return const {};
    final partCell = puzzle.cellAt(partPosition);
    if (partCell.isEmpty ||
        partCell.areaDefinitionId != anchorCell.areaDefinitionId) {
      return const {};
    }
    if (partCell.draftCharacterId != null && !objectType.isOccupiable) {
      return const {};
    }
  }
  return {
    ..._clearedMultiCellObjectsAt(puzzle, footprint),
    for (final (partIndex, partPosition) in footprint.indexed)
      partPosition: Cell(
        areaDefinitionId: puzzle.cellAt(partPosition).areaDefinitionId,
        objectType: objectType,
        objectOrientation: orientation,
        objectPartIndex: partIndex,
        draftCharacterId: puzzle.cellAt(partPosition).draftCharacterId,
      ),
  };
}

Map<CellPosition, Cell> _clearedMultiCellObjectsAt(
  Puzzle puzzle,
  Iterable<CellPosition> positions,
) => {
  for (final position in positions)
    if (puzzle.cellAt(position).objectType?.isMultiCell ?? false)
      for (final instancePosition in objectInstancePositions(puzzle, position))
        instancePosition: _cellWithoutObject(puzzle.cellAt(instancePosition)),
};

bool _isOnMap(Puzzle puzzle, CellPosition position) =>
    position.column >= 0 &&
    position.column < puzzle.columnCount &&
    position.row >= 0 &&
    position.row < puzzle.rowCount;

Map<CellPosition, Cell> _wouldBeCellsAfterPlacingCharacter(
  Puzzle puzzle,
  CellPosition position,
  int characterId,
) {
  final cell = puzzle.cellAt(position);
  final isOnUnusableCell =
      cell.isEmpty || cell.objectType?.isOccupiable == false;
  final sharesLineWithOtherCharacter = _draftPlacements(puzzle).entries.any(
    (placement) =>
        placement.value.id != characterId &&
        (placement.key.row == position.row ||
            placement.key.column == position.column),
  );
  if (isOnUnusableCell || sharesLineWithOtherCharacter) return const {};
  return {
    for (final cellPosition in puzzle.positions)
      cellPosition: _cellAfterPlacingCharacter(
        puzzle.cellAt(cellPosition),
        characterId,
        position,
        cellPosition,
      ),
  };
}

Map<CellPosition, Character> _draftPlacements(Puzzle puzzle) => {
  for (final position in puzzle.positions)
    position: ?_characterWithId(
      puzzle,
      puzzle.cellAt(position).draftCharacterId,
    ),
};

Character? _characterWithId(Puzzle puzzle, int? id) =>
    puzzle.characters.firstWhereOrNull((character) => character.id == id);

Cell _cellAfterPlacingCharacter(
  Cell cell,
  int characterId,
  CellPosition placedPosition,
  CellPosition cellPosition,
) => Cell(
  areaDefinitionId: cell.areaDefinitionId,
  objectType: cell.objectType,
  objectOrientation: cell.objectOrientation,
  objectPartIndex: cell.objectPartIndex,
  draftCharacterId: _draftCharacterIdAfterPlacing(
    characterId,
    placedPosition,
    cellPosition,
    cell,
  ),
);

int? _draftCharacterIdAfterPlacing(
  int characterId,
  CellPosition placedPosition,
  CellPosition cellPosition,
  Cell cell,
) {
  if (cellPosition == placedPosition) return characterId;
  if (cell.draftCharacterId == characterId) return null;
  return cell.draftCharacterId;
}

Map<CellPosition, Cell> _wouldBeCellsAfterErasing(
  Puzzle puzzle,
  CellPosition position,
) {
  final cell = puzzle.cellAt(position);
  if (cell.draftCharacterId != null) {
    return {
      position: Cell(
        areaDefinitionId: cell.areaDefinitionId,
        objectType: cell.objectType,
        objectOrientation: cell.objectOrientation,
        objectPartIndex: cell.objectPartIndex,
      ),
    };
  }
  if (cell.objectType != null) {
    return {
      for (final instancePosition in objectInstancePositions(puzzle, position))
        instancePosition: _cellWithoutObject(puzzle.cellAt(instancePosition)),
    };
  }
  if (cell.isEmpty) return const {};
  if (_wouldRemoveWallWithBorderObject(puzzle, position, null)) {
    return const {};
  }
  return {position: Cell.empty};
}

bool _wouldRemoveWallWithBorderObject(
  Puzzle puzzle,
  CellPosition position,
  int? newAreaDefinitionId,
) {
  if (puzzle.borderObjects.isEmpty) return false;
  final occupiedTouchingEdges = [
    for (final edge in _surroundingEdges(position))
      if (puzzle.borderObjects.containsKey(edge)) edge,
  ];
  if (occupiedTouchingEdges.isEmpty) return false;
  final candidateCells = [...puzzle.cells];
  candidateCells[position.row * puzzle.columnCount + position.column] = Cell(
    areaDefinitionId: newAreaDefinitionId,
  );
  final candidatePuzzle = puzzle.copyWith(cells: candidateCells);
  return occupiedTouchingEdges.any((edge) => !edge.isWallOn(candidatePuzzle));
}

List<BorderEdge> _surroundingEdges(CellPosition position) => [
  BorderEdge.horizontal(
    columnIndex: position.column,
    nextRowIndex: position.row,
  ),
  BorderEdge.horizontal(
    columnIndex: position.column,
    nextRowIndex: position.row + 1,
  ),
  BorderEdge.vertical(nextColumnIndex: position.column, rowIndex: position.row),
  BorderEdge.vertical(
    nextColumnIndex: position.column + 1,
    rowIndex: position.row,
  ),
];

Cell _cellWithoutObject(Cell cell) => Cell(
  areaDefinitionId: cell.areaDefinitionId,
  draftCharacterId: cell.draftCharacterId,
);
