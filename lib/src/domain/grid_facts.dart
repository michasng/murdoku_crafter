import 'cardinal_direction.dart';
import 'cell.dart';
import 'cell_edge.dart';
import 'cell_position.dart';
import 'compute_rooms.dart';
import 'object_instance_positions.dart';
import 'object_type.dart';
import 'puzzle.dart';
import 'room.dart';

final class GridFacts {
  GridFacts(this.puzzle) : rooms = computeRooms(puzzle) {
    roomCells = [for (final room in rooms) room.cells];
    _roomIndexByCell = {
      for (final (index, cells) in roomCells.indexed)
        for (final cell in cells) cell: index,
    };
  }

  final Puzzle puzzle;

  final List<Room> rooms;

  late final List<Set<CellPosition>> roomCells;

  late final Map<CellPosition, int> _roomIndexByCell;

  int? roomIndexOf(CellPosition cell) => _roomIndexByCell[cell];

  List<CellPosition> get occupiableCells => [
    for (final position in puzzle.positions)
      if (_isOccupiable(puzzle.cellAt(position))) position,
  ];

  List<CellPosition> positionsOfObject(ObjectType objectType) => [
    for (final position in puzzle.positions)
      if (puzzle.cellAt(position).objectType == objectType) position,
  ];

  List<CellEdge> cellEdgesOfObject(ObjectType objectType) => [
    for (final entry in puzzle.edgeObjects.entries)
      if (entry.value == objectType) entry.key,
  ];

  bool areInSameRoom(CellPosition first, CellPosition second) =>
      _roomIndexByCell[first] == _roomIndexByCell[second];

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

  bool isInFrontOfObject(CellPosition position, ObjectType objectType) =>
      CellEdge.surrounding(position)
          .any((edge) => puzzle.edgeObjects[edge] == objectType);

  bool rowContainsObject(CellPosition position, ObjectType objectType) {
    if (objectType.isEdgeObject) {
      return cellEdgesOfObject(objectType)
          .any((edge) => edge.alignedRow == position.row);
    }
    return puzzle.positions.any(
      (other) =>
          other.row == position.row &&
          puzzle.cellAt(other).objectType == objectType,
    );
  }

  bool columnContainsObject(CellPosition position, ObjectType objectType) {
    if (objectType.isEdgeObject) {
      return cellEdgesOfObject(objectType)
          .any((edge) => edge.alignedColumn == position.column);
    }
    return puzzle.positions.any(
      (other) =>
          other.column == position.column &&
          puzzle.cellAt(other).objectType == objectType,
    );
  }

  bool roomContainsObject(CellPosition position, ObjectType objectType) {
    final roomIndex = _roomIndexByCell[position];
    if (roomIndex == null) return false;
    final cellsInRoom = roomCells[roomIndex];
    if (objectType.isEdgeObject) {
      return cellEdgesOfObject(objectType)
          .any((edge) => edge.touchingCells(puzzle).any(cellsInRoom.contains));
    }
    return cellsInRoom.any(
      (cell) => puzzle.cellAt(cell).objectType == objectType,
    );
  }

  Set<CardinalDirection> areaEdgeSidesAt(CellPosition position) => {
    for (final direction in CardinalDirection.values)
      if (!areInSameRoom(position, _neighborOf(position, direction)) ||
          !_roomIndexByCell.containsKey(_neighborOf(position, direction)))
        direction,
  };

  bool isAreaCorner(CellPosition position) {
    final sides = areaEdgeSidesAt(position);
    final hasVerticalAreaEdge =
        sides.contains(CardinalDirection.north) ||
        sides.contains(CardinalDirection.south);
    final hasHorizontalAreaEdge =
        sides.contains(CardinalDirection.west) ||
        sides.contains(CardinalDirection.east);
    return hasVerticalAreaEdge && hasHorizontalAreaEdge;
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
