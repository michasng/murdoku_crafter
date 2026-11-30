/// A corner of a cell, in clockwise order starting at the north-east,
/// which is also the bit order of the connected-texture variant mask.
enum CellCorner {
  /// The corner between the north and east sides.
  northEast,

  /// The corner between the east and south sides.
  southEast,

  /// The corner between the south and west sides.
  southWest,

  /// The corner between the west and north sides.
  northWest,
}
