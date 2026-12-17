import 'package:collection/collection.dart';

import 'cell_position.dart';
import 'puzzle.dart';
import 'room.dart';
import 'room_definition.dart';

typedef _Patch = ({int id, RoomDefinition definition, Set<CellPosition> cells});

List<Room> computeRooms(Puzzle puzzle) {
  final patches = _collectPatches(puzzle);
  final patchesByDefinition = patches.groupListsBy((patch) => patch.definition);
  return [
    for (final patch in patches)
      Room(
        id: patch.id,
        definition: patch.definition,
        cells: patch.cells,
        label: _labelOf(patch, patchesByDefinition[patch.definition] ?? []),
        labelCells: _widestRunOfLowestRow(patch.cells),
      ),
  ];
}

String _labelOf(_Patch patch, List<_Patch> siblings) => siblings.length == 1
    ? patch.definition.name
    : '${patch.definition.name} ${siblings.indexOf(patch) + 1}';

List<CellPosition> _widestRunOfLowestRow(Set<CellPosition> cells) {
  final lowestRow = cells.map((cell) => cell.row).max;
  final columns = cells
      .where((cell) => cell.row == lowestRow)
      .map((cell) => cell.column)
      .sorted((first, second) => first.compareTo(second));
  final runs = <List<int>>[];
  for (final column in columns) {
    final currentRun = runs.lastOrNull;
    if (currentRun != null && currentRun.last == column - 1) {
      currentRun.add(column);
    } else {
      runs.add([column]);
    }
  }
  final widestRun = runs.reduce(
    (widest, run) => run.length > widest.length ? run : widest,
  );
  return [
    for (final column in widestRun)
      CellPosition(column: column, row: lowestRow),
  ];
}

List<_Patch> _collectPatches(Puzzle puzzle) {
  final visited = <CellPosition>{};
  final patches = <_Patch>[];
  for (final start in puzzle.positions) {
    final definitionId = puzzle.cellAt(start).roomDefinitionId;
    final roomId = puzzle.cellAt(start).roomId;
    if (definitionId == null || roomId == null || visited.contains(start)) {
      continue;
    }
    final cells = _collectPatch(puzzle, start, definitionId);
    visited.addAll(cells);
    final definition = puzzle.roomDefinitions.firstWhere(
      (definition) => definition.id == definitionId,
    );
    patches.add((id: roomId, definition: definition, cells: cells));
  }
  return patches;
}

Set<CellPosition> _collectPatch(
  Puzzle puzzle,
  CellPosition start,
  int definitionId,
) {
  final patch = {start};
  final pending = [start];
  while (pending.isNotEmpty) {
    final position = pending.removeLast();
    for (final neighbor in _neighborsOf(puzzle, position)) {
      if (puzzle.cellAt(neighbor).roomDefinitionId != definitionId) continue;
      if (patch.add(neighbor)) pending.add(neighbor);
    }
  }
  return patch;
}

Iterable<CellPosition> _neighborsOf(Puzzle puzzle, CellPosition position) =>
    [
      CellPosition(column: position.column - 1, row: position.row),
      CellPosition(column: position.column + 1, row: position.row),
      CellPosition(column: position.column, row: position.row - 1),
      CellPosition(column: position.column, row: position.row + 1),
    ].where(
      (neighbor) =>
          neighbor.column >= 0 &&
          neighbor.column < puzzle.columnCount &&
          neighbor.row >= 0 &&
          neighbor.row < puzzle.rowCount,
    );
