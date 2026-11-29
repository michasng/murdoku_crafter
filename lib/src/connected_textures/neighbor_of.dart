part of 'connected_object_sides.dart';

CellPosition _neighborOf(CellPosition position, CardinalDirection side) =>
    switch (side) {
      CardinalDirection.north => CellPosition(
        column: position.column,
        row: position.row - 1,
      ),
      CardinalDirection.east => CellPosition(
        column: position.column + 1,
        row: position.row,
      ),
      CardinalDirection.south => CellPosition(
        column: position.column,
        row: position.row + 1,
      ),
      CardinalDirection.west => CellPosition(
        column: position.column - 1,
        row: position.row,
      ),
    };
