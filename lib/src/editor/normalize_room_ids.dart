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
    if (puzzle.cellAt(start).roomDefinitionId == null ||
        visited.contains(start)) {
      continue;
    }
    final region = puzzle.connectedRoomCellsFrom(start);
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

Cell _withRoomId(Cell cell, int? roomId) => cell.copyWith(roomId: () => roomId);
