part of 'connected_object_corners.dart';

CellPosition _diagonalOf(CellPosition position, CellCorner corner) =>
    switch (corner) {
      CellCorner.northEast => CellPosition(
        column: position.column + 1,
        row: position.row - 1,
      ),
      CellCorner.southEast => CellPosition(
        column: position.column + 1,
        row: position.row + 1,
      ),
      CellCorner.southWest => CellPosition(
        column: position.column - 1,
        row: position.row + 1,
      ),
      CellCorner.northWest => CellPosition(
        column: position.column - 1,
        row: position.row - 1,
      ),
    };
