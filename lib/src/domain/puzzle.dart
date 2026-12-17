import 'package:collection/collection.dart';

import '../theme/app_palette.dart';
import 'border_edge.dart';
import 'cell.dart';
import 'cell_position.dart';
import 'character.dart';
import 'object_type.dart';
import 'puzzle_settings.dart';
import 'puzzle_status.dart';
import 'room_definition.dart';
import 'solution.dart';

final class Puzzle {
  const Puzzle({
    required this.id,
    required this.name,
    required this.columnCount,
    required this.rowCount,
    required this.cells,
    required this.roomDefinitions,
    required this.characters,
    required this.status,
    this.description = '',
    this.palette,
    this.borderObjects = const {},
    this.solution,
    this.difficulty,
  }) : assert(cells.length == columnCount * rowCount);

  final String id;

  final String name;

  final String description;

  // Null falls back to the global palette.
  final AppPalette? palette;

  final int columnCount;

  final int rowCount;

  final List<Cell> cells;

  final List<RoomDefinition> roomDefinitions;

  final List<Character> characters;

  final PuzzleStatus status;

  final Map<BorderEdge, ObjectType> borderObjects;

  final Solution? solution;

  final int? difficulty;

  Iterable<CellPosition> get positions => Iterable.generate(
    cells.length,
    (index) =>
        CellPosition(column: index % columnCount, row: index ~/ columnCount),
  );

  int get nextRoomId {
    final highestRoomId = cells.map((cell) => cell.roomId).nonNulls.maxOrNull;
    return highestRoomId == null ? 0 : highestRoomId + 1;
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

  // Edge-connected cells sharing the start cell's room definition.
  Set<CellPosition> connectedRoomCellsFrom(CellPosition start) {
    final definitionId = cellAt(start).roomDefinitionId;
    final region = {start};
    final pending = [start];
    while (pending.isNotEmpty) {
      for (final neighbor in neighborsOf(pending.removeLast())) {
        if (cellAt(neighbor).roomDefinitionId != definitionId) continue;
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

  PuzzleSettings get settings =>
      PuzzleSettings(name: name, description: description, palette: palette);

  Puzzle withSettings(PuzzleSettings settings) => copyWith(
    name: settings.name,
    description: settings.description,
    palette: () => settings.palette,
  );

  // Function-typed so that palette, solution and difficulty can be cleared to
  // null.
  Puzzle copyWith({
    String? id,
    String? name,
    String? description,
    AppPalette? Function()? palette,
    List<Cell>? cells,
    List<RoomDefinition>? roomDefinitions,
    List<Character>? characters,
    PuzzleStatus? status,
    Map<BorderEdge, ObjectType>? borderObjects,
    Solution? Function()? solution,
    int? Function()? difficulty,
  }) => Puzzle(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    palette: palette == null ? this.palette : palette(),
    columnCount: columnCount,
    rowCount: rowCount,
    cells: cells ?? this.cells,
    roomDefinitions: roomDefinitions ?? this.roomDefinitions,
    characters: characters ?? this.characters,
    status: status ?? this.status,
    borderObjects: borderObjects ?? this.borderObjects,
    solution: solution == null ? this.solution : solution(),
    difficulty: difficulty == null ? this.difficulty : difficulty(),
  );

  @override
  bool operator ==(Object other) =>
      other is Puzzle &&
      other.id == id &&
      other.name == name &&
      other.description == description &&
      other.palette == palette &&
      other.columnCount == columnCount &&
      other.rowCount == rowCount &&
      const ListEquality<Cell>().equals(other.cells, cells) &&
      const ListEquality<RoomDefinition>().equals(
        other.roomDefinitions,
        roomDefinitions,
      ) &&
      const ListEquality<Character>().equals(other.characters, characters) &&
      other.status == status &&
      const MapEquality<BorderEdge, ObjectType>().equals(
        other.borderObjects,
        borderObjects,
      ) &&
      other.solution == solution &&
      other.difficulty == difficulty;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    palette,
    columnCount,
    rowCount,
    Object.hashAll(cells),
    Object.hashAll(roomDefinitions),
    Object.hashAll(characters),
    status,
    const MapEquality<BorderEdge, ObjectType>().hash(borderObjects),
    solution,
    difficulty,
  );
}
