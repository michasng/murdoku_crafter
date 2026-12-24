import 'package:collection/collection.dart';

import 'area.dart';
import 'area_definition.dart';
import 'cell_position.dart';
import 'puzzle.dart';

typedef _Patch = ({int id, AreaDefinition definition, Set<CellPosition> cells});

List<Area> computeAreas(Puzzle puzzle) {
  final patches = _collectPatches(puzzle);
  final patchesByDefinition = patches.groupListsBy((patch) => patch.definition);
  return [
    for (final patch in patches)
      Area(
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
    final definitionId = puzzle.cellAt(start).areaDefinitionId;
    final areaId = puzzle.cellAt(start).areaId;
    if (definitionId == null || areaId == null || visited.contains(start)) {
      continue;
    }
    final cells = puzzle.connectedAreaCellsFrom(start);
    visited.addAll(cells);
    final definition = puzzle.areaDefinitions.firstWhere(
      (definition) => definition.id == definitionId,
    );
    patches.add((id: areaId, definition: definition, cells: cells));
  }
  return patches;
}
