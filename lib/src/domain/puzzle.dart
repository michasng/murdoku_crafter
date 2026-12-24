import 'package:collection/collection.dart';

import '../theme/app_color_scheme.dart';
import 'area_definition.dart';
import 'cell.dart';
import 'cell_edge.dart';
import 'cell_position.dart';
import 'object_type.dart';
import 'person.dart';
import 'puzzle_settings.dart';
import 'puzzle_status.dart';
import 'solution.dart';

final class Puzzle {
  const Puzzle({
    required this.id,
    required this.name,
    required this.columnCount,
    required this.rowCount,
    required this.cells,
    required this.areaDefinitions,
    required this.persons,
    required this.status,
    this.description = '',
    this.colorScheme,
    this.edgeObjects = const {},
    this.solution,
    this.difficulty,
  }) : assert(cells.length == columnCount * rowCount);

  final String id;

  final String name;

  final String description;

  // Null falls back to the global color scheme.
  final AppColorScheme? colorScheme;

  final int columnCount;

  final int rowCount;

  final List<Cell> cells;

  final List<AreaDefinition> areaDefinitions;

  final List<Person> persons;

  final PuzzleStatus status;

  final Map<CellEdge, ObjectType> edgeObjects;

  final Solution? solution;

  final int? difficulty;

  Iterable<CellPosition> get positions => Iterable.generate(
    cells.length,
    (index) =>
        CellPosition(column: index % columnCount, row: index ~/ columnCount),
  );

  int get nextAreaId {
    final highestAreaId = cells.map((cell) => cell.areaId).nonNulls.maxOrNull;
    return highestAreaId == null ? 0 : highestAreaId + 1;
  }

  bool contains(CellPosition position) =>
      position.column >= 0 &&
      position.column < columnCount &&
      position.row >= 0 &&
      position.row < rowCount;

  Iterable<CellPosition> neighborsOf(CellPosition position) => [
    CellPosition(column: position.column - 1, row: position.row),
    CellPosition(column: position.column + 1, row: position.row),
    CellPosition(column: position.column, row: position.row - 1),
    CellPosition(column: position.column, row: position.row + 1),
  ].where(contains);

  // Edge-connected cells sharing the start cell's area definition.
  Set<CellPosition> connectedAreaCellsFrom(CellPosition start) {
    final definitionId = cellAt(start).areaDefinitionId;
    final region = {start};
    final pending = [start];
    while (pending.isNotEmpty) {
      for (final neighbor in neighborsOf(pending.removeLast())) {
        if (cellAt(neighbor).areaDefinitionId != definitionId) continue;
        if (region.add(neighbor)) pending.add(neighbor);
      }
    }
    return region;
  }

  Cell cellAt(CellPosition position) =>
      cells[position.row * columnCount + position.column];

  Puzzle withCellAt(CellPosition position, Cell cell) {
    final updatedCells = [...cells];
    updatedCells[position.row * columnCount + position.column] = cell;
    return copyWith(cells: updatedCells);
  }

  PuzzleSettings get settings => PuzzleSettings(
    name: name,
    description: description,
    colorScheme: colorScheme,
  );

  Puzzle withSettings(PuzzleSettings settings) => copyWith(
    name: settings.name,
    description: settings.description,
    colorScheme: () => settings.colorScheme,
  );

  // Function-typed so that colorScheme, solution and difficulty can be cleared
  // to null.
  Puzzle copyWith({
    String? id,
    String? name,
    String? description,
    AppColorScheme? Function()? colorScheme,
    List<Cell>? cells,
    List<AreaDefinition>? areaDefinitions,
    List<Person>? persons,
    PuzzleStatus? status,
    Map<CellEdge, ObjectType>? edgeObjects,
    Solution? Function()? solution,
    int? Function()? difficulty,
  }) => Puzzle(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    colorScheme: colorScheme == null ? this.colorScheme : colorScheme(),
    columnCount: columnCount,
    rowCount: rowCount,
    cells: cells ?? this.cells,
    areaDefinitions: areaDefinitions ?? this.areaDefinitions,
    persons: persons ?? this.persons,
    status: status ?? this.status,
    edgeObjects: edgeObjects ?? this.edgeObjects,
    solution: solution == null ? this.solution : solution(),
    difficulty: difficulty == null ? this.difficulty : difficulty(),
  );

  @override
  bool operator ==(Object other) =>
      other is Puzzle &&
      other.id == id &&
      other.name == name &&
      other.description == description &&
      other.colorScheme == colorScheme &&
      other.columnCount == columnCount &&
      other.rowCount == rowCount &&
      const ListEquality<Cell>().equals(other.cells, cells) &&
      const ListEquality<AreaDefinition>().equals(
        other.areaDefinitions,
        areaDefinitions,
      ) &&
      const ListEquality<Person>().equals(other.persons, persons) &&
      other.status == status &&
      const MapEquality<CellEdge, ObjectType>().equals(
        other.edgeObjects,
        edgeObjects,
      ) &&
      other.solution == solution &&
      other.difficulty == difficulty;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    colorScheme,
    columnCount,
    rowCount,
    Object.hashAll(cells),
    Object.hashAll(areaDefinitions),
    Object.hashAll(persons),
    status,
    const MapEquality<CellEdge, ObjectType>().hash(edgeObjects),
    solution,
    difficulty,
  );
}
