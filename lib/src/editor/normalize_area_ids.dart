import 'package:collection/collection.dart';

import '../domain/index.dart';

// Each connected region of one area definition becomes exactly one area: a
// merged region keeps the lowest area id, and split-off regions get fresh ones.
Puzzle normalizeAreaIds(Puzzle puzzle) {
  final visited = <CellPosition>{};
  final claimedAreaIds = <int>{};
  var nextAreaId = puzzle.nextAreaId;
  final areaIdByPosition = <CellPosition, int>{};
  for (final start in puzzle.positions) {
    if (puzzle.cellAt(start).areaDefinitionId == null ||
        visited.contains(start)) {
      continue;
    }
    final region = puzzle.connectedAreaCellsFrom(start);
    visited.addAll(region);
    final unclaimedAreaId = region
        .map((position) => puzzle.cellAt(position).areaId)
        .nonNulls
        .where((areaId) => !claimedAreaIds.contains(areaId))
        .minOrNull;
    final areaId = unclaimedAreaId ?? nextAreaId++;
    claimedAreaIds.add(areaId);
    for (final position in region) {
      areaIdByPosition[position] = areaId;
    }
  }
  return puzzle.copyWith(
    cells: [
      for (final position in puzzle.positions)
        _withAreaId(puzzle.cellAt(position), areaIdByPosition[position]),
    ],
  );
}

Cell _withAreaId(Cell cell, int? areaId) => cell.copyWith(areaId: () => areaId);
