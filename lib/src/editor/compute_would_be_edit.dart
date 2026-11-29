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
  ObjectTool(:final objectType) => _wouldBeCellsAfterPlacingObject(
    puzzle,
    position,
    objectType,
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

Map<CellPosition, Cell> _wouldBeCellsAfterPaintingArea(
  Puzzle puzzle,
  CellPosition position,
  int areaDefinitionId,
) {
  final cell = puzzle.cellAt(position);
  return {
    position: Cell(
      areaDefinitionId: areaDefinitionId,
      objectType: cell.objectType,
      draftCharacterId: cell.draftCharacterId,
    ),
  };
}

Map<CellPosition, Cell> _wouldBeCellsAfterPlacingObject(
  Puzzle puzzle,
  CellPosition position,
  ObjectType objectType,
) {
  final cell = puzzle.cellAt(position);
  final isRefused =
      cell.isEmpty ||
      (cell.draftCharacterId != null && !objectType.isOccupiable);
  if (isRefused) return const {};
  return {
    position: Cell(
      areaDefinitionId: cell.areaDefinitionId,
      objectType: objectType,
      draftCharacterId: cell.draftCharacterId,
    ),
  };
}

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
) => {position: _cellAfterErasing(puzzle.cellAt(position))};

Cell _cellAfterErasing(Cell cell) {
  if (cell.draftCharacterId != null) {
    return Cell(
      areaDefinitionId: cell.areaDefinitionId,
      objectType: cell.objectType,
    );
  }
  if (cell.objectType != null) {
    return Cell(areaDefinitionId: cell.areaDefinitionId);
  }
  return Cell.empty;
}
