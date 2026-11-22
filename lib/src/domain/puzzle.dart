import 'package:collection/collection.dart';

import 'area_definition.dart';
import 'cell.dart';
import 'cell_position.dart';
import 'character.dart';
import 'puzzle_status.dart';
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
    required this.areaDefinitions,
    required this.characters,
    required this.status,
    this.solution,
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

  /// The area definitions cells can be painted with.
  final List<AreaDefinition> areaDefinitions;

  /// The characters to place, including the victim.
  final List<Character> characters;

  /// Whether the puzzle is verified to have exactly one solution.
  final PuzzleStatus status;

  /// The verified solution; set only when [status] is [PuzzleStatus.valid].
  final Solution? solution;

  /// The positions of all cells in reading order (row by row).
  Iterable<CellPosition> get positions => Iterable.generate(
    cells.length,
    (index) =>
        CellPosition(column: index % columnCount, row: index ~/ columnCount),
  );

  /// The cell at [position].
  Cell cellAt(CellPosition position) =>
      cells[position.row * columnCount + position.column];

  /// A copy with the given fields replaced; [solution] returns the new
  /// solution, so that it can be cleared.
  Puzzle copyWith({
    String? id,
    String? name,
    List<Cell>? cells,
    List<AreaDefinition>? areaDefinitions,
    List<Character>? characters,
    PuzzleStatus? status,
    Solution? Function()? solution,
  }) => Puzzle(
    id: id ?? this.id,
    name: name ?? this.name,
    columnCount: columnCount,
    rowCount: rowCount,
    cells: cells ?? this.cells,
    areaDefinitions: areaDefinitions ?? this.areaDefinitions,
    characters: characters ?? this.characters,
    status: status ?? this.status,
    solution: solution == null ? this.solution : solution(),
  );

  @override
  bool operator ==(Object other) =>
      other is Puzzle &&
      other.id == id &&
      other.name == name &&
      other.columnCount == columnCount &&
      other.rowCount == rowCount &&
      const ListEquality<Cell>().equals(other.cells, cells) &&
      const ListEquality<AreaDefinition>().equals(
        other.areaDefinitions,
        areaDefinitions,
      ) &&
      const ListEquality<Character>().equals(other.characters, characters) &&
      other.status == status &&
      other.solution == solution;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    columnCount,
    rowCount,
    Object.hashAll(cells),
    Object.hashAll(areaDefinitions),
    Object.hashAll(characters),
    status,
    solution,
  );
}
