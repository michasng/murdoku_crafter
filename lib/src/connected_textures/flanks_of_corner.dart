part of 'pocket_corners_of.dart';

Set<CardinalDirection> _flanksOfCorner(CellCorner corner) => switch (corner) {
  CellCorner.northEast => {CardinalDirection.north, CardinalDirection.east},
  CellCorner.southEast => {CardinalDirection.east, CardinalDirection.south},
  CellCorner.southWest => {CardinalDirection.south, CardinalDirection.west},
  CellCorner.northWest => {CardinalDirection.west, CardinalDirection.north},
};
