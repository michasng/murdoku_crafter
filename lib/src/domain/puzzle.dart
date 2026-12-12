import 'package:collection/collection.dart';

import 'border_edge.dart';
import 'cell.dart';
import 'cell_position.dart';
import 'character.dart';
import 'object_type.dart';
import 'puzzle_status.dart';
import 'room_definition.dart';
import 'solution.dart';

/// One complete Murdoku: a map of cells plus characters with clues.
final class Puzzle {
  /// Creates a puzzle; [cells] are in reading order (row by row).
  const Puzzle({
    required this.id,
    required this.name,
    required this.columnCount,
    required this.rowCount,
    required this.cells,
    required this.roomDefinitions,
    required this.characters,
    required this.status,
    this.borderObjects = const {},
    this.solution,
    this.difficulty,
  }) : assert(cells.length == columnCount * rowCount);

  /// The ID, unique among stored puzzles.
  final String id;

  /// The name shown in the menu.
  final String name;

  /// The number of columns of the canvas.
  final int columnCount;

  /// The number of rows of the canvas.
  final int rowCount;

  /// All cells of the canvas in reading order (row by row).
  final List<Cell> cells;

  /// The room definitions cells can be painted with.
  final List<RoomDefinition> roomDefinitions;

  /// The characters to place, including the victim.
  final List<Character> characters;

  /// Whether the puzzle is verified to have exactly one solution.
  final PuzzleStatus status;

  /// Border objects placed on canonical wall edges of the map.
  final Map<BorderEdge, ObjectType> borderObjects;

  /// The verified solution; set only when [status] is [PuzzleStatus.valid].
  final Solution? solution;

  /// How hard the verified solution is to find; set only when [status] is
  /// [PuzzleStatus.valid].
  final int? difficulty;

  /// The positions of all cells in reading order (row by row).
  Iterable<CellPosition> get positions => Iterable.generate(
    cells.length,
    (index) =>
        CellPosition(column: index % columnCount, row: index ~/ columnCount),
  );

  /// The cell at [position].
  Cell cellAt(CellPosition position) =>
      cells[position.row * columnCount + position.column];

  /// A copy with the cell at [position] replaced by [cell].
  Puzzle withCellAt(CellPosition position, Cell cell) {
    final updatedCells = [...cells];
    updatedCells[position.row * columnCount + position.column] = cell;
    return copyWith(cells: updatedCells);
  }

  /// A copy with the given fields replaced; [solution] and [difficulty]
  /// return the new value, so that it can be cleared.
  Puzzle copyWith({
    String? id,
    String? name,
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
