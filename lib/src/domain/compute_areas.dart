import 'package:collection/collection.dart';

import 'area.dart';
import 'area_definition.dart';
import 'cell_position.dart';
import 'puzzle.dart';

typedef _Patch = ({AreaDefinition definition, Set<CellPosition> cells});

/// The areas of [puzzle]'s map in reading order of each area's top-left-most
/// cell; an area definition forming several areas numbers their labels.
List<Area> computeAreas(Puzzle puzzle) {
  final patches = _collectPatches(puzzle);
  final patchesByDefinition = patches.groupListsBy((patch) => patch.definition);
  return [
    for (final patch in patches)
      Area(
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
  for (var row = 0; row < puzzle.rowCount; row++) {
    for (var column = 0; column < puzzle.columnCount; column++) {
      final start = CellPosition(column: column, row: row);
      final definitionId = puzzle.cellAt(start).areaDefinitionId;
      if (definitionId == null || visited.contains(start)) continue;
      final cells = _collectPatch(puzzle, start, definitionId);
      visited.addAll(cells);
      final definition = puzzle.areaDefinitions.firstWhere(
        (definition) => definition.id == definitionId,
      );
      patches.add((definition: definition, cells: cells));
    }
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
      if (puzzle.cellAt(neighbor).areaDefinitionId != definitionId) continue;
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
