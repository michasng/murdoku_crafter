import 'package:collection/collection.dart';

import '../domain/index.dart';
import 'normalize_room_ids.dart';
import 'tool/index.dart';

Map<CellPosition, Cell> computeWouldBeEdit(
  Puzzle puzzle,
  EditorTool tool,
  CellPosition position,
) {
  final wouldBeEdit = _computeToolEdit(puzzle, tool, position);
  if (_wouldBreakReferencedRoom(puzzle, wouldBeEdit)) return const {};
  return wouldBeEdit;
}

// Clues point to rooms by id, so a referenced room must stay one room and keep
// at least one cell.
bool _wouldBreakReferencedRoom(
  Puzzle puzzle,
  Map<CellPosition, Cell> wouldBeEdit,
) {
  if (wouldBeEdit.isEmpty) return false;
  final referencedRoomIds = {
    for (final character in puzzle.characters)
      ...character.clue.referencedRoomIds,
  };
  if (referencedRoomIds.isEmpty) return false;
  final editedPuzzle = normalizeRoomIds(
    puzzle.copyWith(
      cells: [
        for (final position in puzzle.positions)
          wouldBeEdit[position] ?? puzzle.cellAt(position),
      ],
    ),
  );
  final remainingRoomIds = {
    for (final position in editedPuzzle.positions)
      editedPuzzle.cellAt(position).roomId,
  };
  if (!remainingRoomIds.containsAll(referencedRoomIds)) return true;
  return puzzle.positions.any((position) {
    final cell = puzzle.cellAt(position);
    final editedCell = editedPuzzle.cellAt(position);
    final keptDefinition =
        cell.roomDefinitionId != null &&
        cell.roomDefinitionId == editedCell.roomDefinitionId;
    return keptDefinition &&
        cell.roomId != editedCell.roomId &&
        (referencedRoomIds.contains(cell.roomId) ||
            referencedRoomIds.contains(editedCell.roomId));
  });
}

Map<CellPosition, Cell> _computeToolEdit(
  Puzzle puzzle,
  EditorTool tool,
  CellPosition position,
) => _changedCells(puzzle, switch (tool) {
  RoomTool(:final roomDefinitionId) => _wouldBeCellsAfterPaintingRoom(
    puzzle,
    position,
    roomDefinitionId,
  ),
  ObjectTool(:final objectType, :final variant, :final orientation) =>
    _wouldBeCellsAfterPlacingObject(
      puzzle,
      position,
      objectType,
      variant,
      orientation,
    ),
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

Map<CellPosition, Cell> _wouldBeCellsAfterPaintingRoom(
  Puzzle puzzle,
  CellPosition position,
  int roomDefinitionId,
) {
  final cell = puzzle.cellAt(position);
  if (cell.roomDefinitionId == roomDefinitionId) return const {};
  if (objectInstancePositions(puzzle, position).length > 1) return const {};
  final roomId = _roomIdForPainting(puzzle, position, roomDefinitionId);
  final paintedCell = Cell(roomDefinitionId: roomDefinitionId, roomId: roomId);
  if (_wouldRemoveWallWithBorderObject(puzzle, position, paintedCell)) {
    return const {};
  }
  return {
    position: Cell(
      roomDefinitionId: roomDefinitionId,
      roomId: roomId,
      objectType: cell.objectType,
      objectVariant: cell.objectVariant,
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
  ObjectVariant variant,
  CardinalDirection orientation,
) {
  if (objectType.isBorderObject) return const {};
  if (!variant.isMultiCell) {
    final cell = puzzle.cellAt(position);
    final isRefused =
        cell.isEmpty ||
        (cell.draftCharacterId != null && !objectType.isOccupiable);
    if (isRefused) return const {};
    return {
      ..._clearedMultiCellObjectsAt(puzzle, [position]),
      position: Cell(
        roomDefinitionId: cell.roomDefinitionId,
        roomId: cell.roomId,
        objectType: objectType,
        objectVariant: objectType.storedVariant(variant),
        draftCharacterId: cell.draftCharacterId,
      ),
    };
  }
  final footprint = objectFootprintPositions(variant, position, orientation);
  final anchorCell = puzzle.cellAt(position);
  if (anchorCell.isEmpty) return const {};
  for (final partPosition in footprint) {
    if (!_isOnMap(puzzle, partPosition)) return const {};
    final partCell = puzzle.cellAt(partPosition);
    if (partCell.isEmpty ||
        partCell.roomDefinitionId != anchorCell.roomDefinitionId) {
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
        roomDefinitionId: puzzle.cellAt(partPosition).roomDefinitionId,
        roomId: puzzle.cellAt(partPosition).roomId,
        objectType: objectType,
        objectVariant: objectType.storedVariant(variant),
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
    if (puzzle.cellAt(position).resolvedObjectVariant?.isMultiCell ?? false)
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
  roomDefinitionId: cell.roomDefinitionId,
  roomId: cell.roomId,
  objectType: cell.objectType,
  objectVariant: cell.objectVariant,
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
        roomDefinitionId: cell.roomDefinitionId,
        roomId: cell.roomId,
        objectType: cell.objectType,
        objectVariant: cell.objectVariant,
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
  if (_wouldRemoveWallWithBorderObject(puzzle, position, Cell.empty)) {
    return const {};
  }
  return {position: Cell.empty};
}

bool _wouldRemoveWallWithBorderObject(
  Puzzle puzzle,
  CellPosition position,
  Cell candidateCell,
) {
  if (puzzle.borderObjects.isEmpty) return false;
  final occupiedTouchingEdges = [
    for (final edge in BorderEdge.surrounding(position))
      if (puzzle.borderObjects.containsKey(edge)) edge,
  ];
  if (occupiedTouchingEdges.isEmpty) return false;
  final candidatePuzzle = puzzle.withCellAt(position, candidateCell);
  return occupiedTouchingEdges.any((edge) => !edge.isWallOn(candidatePuzzle));
}

Cell _cellWithoutObject(Cell cell) => Cell(
  roomDefinitionId: cell.roomDefinitionId,
  roomId: cell.roomId,
  draftCharacterId: cell.draftCharacterId,
);

int _roomIdForPainting(
  Puzzle puzzle,
  CellPosition position,
  int roomDefinitionId,
) {
  final neighboringRoomId =
      [
            CellPosition(column: position.column - 1, row: position.row),
            CellPosition(column: position.column + 1, row: position.row),
            CellPosition(column: position.column, row: position.row - 1),
            CellPosition(column: position.column, row: position.row + 1),
          ]
          .where((neighbor) => _isOnMap(puzzle, neighbor))
          .map(puzzle.cellAt)
          .where((cell) => cell.roomDefinitionId == roomDefinitionId)
          .map((cell) => cell.roomId)
          .firstOrNull;
  return neighboringRoomId ?? puzzle.nextRoomId;
}
