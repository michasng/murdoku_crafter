import 'border_edge.dart';
import 'cardinal_direction.dart';
import 'cell.dart';
import 'cell_position.dart';
import 'compute_rooms.dart';
import 'object_instance_positions.dart';
import 'object_type.dart';
import 'puzzle.dart';

/// Read-only facts about a puzzle's map that conditions look up repeatedly.
final class MapFacts {
  /// Collects the facts about [puzzle]'s map.
  MapFacts(this.puzzle)
    : roomCells = [for (final room in computeRooms(puzzle)) room.cells] {
    _roomIndexByCell = {
      for (final (index, cells) in roomCells.indexed)
        for (final cell in cells) cell: index,
    };
  }

  /// The puzzle whose map is described.
  final Puzzle puzzle;

  /// The cells of each room of the map.
  final List<Set<CellPosition>> roomCells;

  late final Map<CellPosition, int> _roomIndexByCell;

  /// The cells of the map a character can stand on, in reading order.
  List<CellPosition> get occupiableCells => [
    for (final position in puzzle.positions)
      if (_isOccupiable(puzzle.cellAt(position))) position,
  ];

  /// The positions of all objects of [objectType].
  List<CellPosition> positionsOfObject(ObjectType objectType) => [
    for (final position in puzzle.positions)
      if (puzzle.cellAt(position).objectType == objectType) position,
  ];

  /// The border edges holding an object of [objectType].
  List<BorderEdge> borderEdgesOfObject(ObjectType objectType) => [
    for (final entry in puzzle.borderObjects.entries)
      if (entry.value == objectType) entry.key,
  ];

  /// Whether [first] and [second] belong to the same room.
  bool areInSameRoom(CellPosition first, CellPosition second) =>
      _roomIndexByCell[first] == _roomIndexByCell[second];

  /// Whether [position] is directly beside an object of [objectType] in the
  /// same room, excluding the object instance at [position].
  bool isBesideObject(CellPosition position, ObjectType objectType) {
    final sameInstance = objectInstancePositions(puzzle, position);
    return [
      for (final direction in CardinalDirection.values)
        _neighborOf(position, direction),
    ].any(
      (neighbor) =>
          !sameInstance.contains(neighbor) &&
          _roomIndexByCell.containsKey(neighbor) &&
          areInSameRoom(position, neighbor) &&
          puzzle.cellAt(neighbor).objectType == objectType,
    );
  }

  /// Whether [position] touches a wall holding a border object of [objectType].
  bool isInFrontOfObject(CellPosition position, ObjectType objectType) =>
      BorderEdge.surrounding(position)
          .any((edge) => puzzle.borderObjects[edge] == objectType);

  /// Whether the row of [position] holds an object of [objectType].
  bool rowContainsObject(CellPosition position, ObjectType objectType) {
    if (objectType.isBorderObject) {
      return borderEdgesOfObject(objectType)
          .any((edge) => edge.alignedRow == position.row);
    }
    return puzzle.positions.any(
      (other) =>
          other.row == position.row &&
          puzzle.cellAt(other).objectType == objectType,
    );
  }

  /// Whether the column of [position] holds an object of [objectType].
  bool columnContainsObject(CellPosition position, ObjectType objectType) {
    if (objectType.isBorderObject) {
      return borderEdgesOfObject(objectType)
          .any((edge) => edge.alignedColumn == position.column);
    }
    return puzzle.positions.any(
      (other) =>
          other.column == position.column &&
          puzzle.cellAt(other).objectType == objectType,
    );
  }

  /// Whether the room of [position] contains an object of [objectType].
  bool roomContainsObject(CellPosition position, ObjectType objectType) {
    final roomIndex = _roomIndexByCell[position];
    if (roomIndex == null) return false;
    final cellsInRoom = roomCells[roomIndex];
    if (objectType.isBorderObject) {
      return borderEdgesOfObject(objectType)
          .any((edge) => edge.touchingCells(puzzle).any(cellsInRoom.contains));
    }
    return cellsInRoom.any(
      (cell) => puzzle.cellAt(cell).objectType == objectType,
    );
  }

  /// The sides of the cell at [position] that are a wall: the neighbor there
  /// is in another room, empty, or off the map.
  Set<CardinalDirection> wallSidesAt(CellPosition position) => {
    for (final direction in CardinalDirection.values)
      if (!areInSameRoom(position, _neighborOf(position, direction)) ||
          !_roomIndexByCell.containsKey(_neighborOf(position, direction)))
        direction,
  };

  /// Whether the cell at [position] has walls on at least two perpendicular
  /// sides.
  bool isCorner(CellPosition position) {
    final sides = wallSidesAt(position);
    final hasVerticalWall =
        sides.contains(CardinalDirection.north) ||
        sides.contains(CardinalDirection.south);
    final hasHorizontalWall =
        sides.contains(CardinalDirection.west) ||
        sides.contains(CardinalDirection.east);
    return hasVerticalWall && hasHorizontalWall;
  }

  CellPosition _neighborOf(
    CellPosition position,
    CardinalDirection direction,
  ) => switch (direction) {
    CardinalDirection.north => CellPosition(
      column: position.column,
      row: position.row - 1,
    ),
    CardinalDirection.south => CellPosition(
      column: position.column,
      row: position.row + 1,
    ),
    CardinalDirection.west => CellPosition(
      column: position.column - 1,
      row: position.row,
    ),
    CardinalDirection.east => CellPosition(
      column: position.column + 1,
      row: position.row,
    ),
  };

  bool _isOccupiable(Cell cell) =>
      !cell.isEmpty && cell.objectType?.isOccupiable != false;
}
