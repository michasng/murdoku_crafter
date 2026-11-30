import 'package:murdoku_maker/src/domain/index.dart';

/// A kitchen area, so that puzzles can have walls between two areas.
const kitchen = AreaDefinition(
  id: 1,
  name: 'Küche',
  texture: AreaTexture.woodPlanks,
);

/// A dining room area, so that puzzles can have walls between two areas.
const diningRoom = AreaDefinition(
  id: 2,
  name: 'Esszimmer',
  texture: AreaTexture.sand,
);

/// A puzzle drawn from [rows]: `1` is the kitchen floor, `2` the dining
/// room floor, `.` an empty cell, `T` a kitchen table, `t` a dining room
/// table and `C` a kitchen carpet.
Puzzle puzzleFromRows(List<String> rows) => Puzzle(
  id: 'id',
  name: 'Villa',
  columnCount: rows.first.length,
  rowCount: rows.length,
  cells: [
    for (final row in rows)
      for (final symbol in row.split(''))
        switch (symbol) {
          '1' => Cell(areaDefinitionId: kitchen.id),
          '2' => Cell(areaDefinitionId: diningRoom.id),
          'T' => Cell(
            areaDefinitionId: kitchen.id,
            objectType: ObjectType.table,
          ),
          't' => Cell(
            areaDefinitionId: diningRoom.id,
            objectType: ObjectType.table,
          ),
          'C' => Cell(
            areaDefinitionId: kitchen.id,
            objectType: ObjectType.carpet,
          ),
          _ => Cell.empty,
        },
  ],
  areaDefinitions: const [kitchen, diningRoom],
  characters: const [],
  status: PuzzleStatus.unchecked,
);
