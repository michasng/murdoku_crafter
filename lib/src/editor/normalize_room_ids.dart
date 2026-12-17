import 'package:collection/collection.dart';

import '../domain/index.dart';

// Each connected region of one room definition becomes exactly one room: a
// merged region keeps the lowest room id, and split-off regions get fresh ones.
Puzzle normalizeRoomIds(Puzzle puzzle) {
  final visited = <CellPosition>{};
  final claimedRoomIds = <int>{};
  var nextRoomId = puzzle.nextRoomId;
  final roomIdByPosition = <CellPosition, int>{};
  for (final start in puzzle.positions) {
    final definitionId = puzzle.cellAt(start).roomDefinitionId;
    if (definitionId == null || visited.contains(start)) continue;
    final region = _collectRegion(puzzle, start, definitionId);
    visited.addAll(region);
    final unclaimedRoomId = region
        .map((position) => puzzle.cellAt(position).roomId)
        .nonNulls
        .where((roomId) => !claimedRoomIds.contains(roomId))
        .minOrNull;
    final roomId = unclaimedRoomId ?? nextRoomId++;
    claimedRoomIds.add(roomId);
    for (final position in region) {
      roomIdByPosition[position] = roomId;
    }
  }
  return puzzle.copyWith(
    cells: [
      for (final position in puzzle.positions)
        _withRoomId(puzzle.cellAt(position), roomIdByPosition[position]),
    ],
  );
}

Cell _withRoomId(Cell cell, int? roomId) => Cell(
  roomDefinitionId: cell.roomDefinitionId,
  roomId: roomId,
  objectType: cell.objectType,
  objectVariant: cell.objectVariant,
  objectOrientation: cell.objectOrientation,
  objectPartIndex: cell.objectPartIndex,
  draftCharacterId: cell.draftCharacterId,
);

Set<CellPosition> _collectRegion(
  Puzzle puzzle,
  CellPosition start,
  int definitionId,
) {
  final region = {start};
  final pending = [start];
  while (pending.isNotEmpty) {
    final position = pending.removeLast();
    for (final neighbor in [
      CellPosition(column: position.column - 1, row: position.row),
      CellPosition(column: position.column + 1, row: position.row),
      CellPosition(column: position.column, row: position.row - 1),
      CellPosition(column: position.column, row: position.row + 1),
    ]) {
      final onMap =
          neighbor.column >= 0 &&
          neighbor.column < puzzle.columnCount &&
          neighbor.row >= 0 &&
          neighbor.row < puzzle.rowCount;
      if (!onMap || puzzle.cellAt(neighbor).roomDefinitionId != definitionId) {
        continue;
      }
      if (region.add(neighbor)) pending.add(neighbor);
    }
  }
  return region;
}
