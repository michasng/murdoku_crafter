import '../../domain/index.dart';

/// The [cells] for which no cell of [partnerCells] outside their row and
/// column satisfies [holds], so a relation with the partner cannot hold.
Set<CellPosition> findUnsupportedCells(
  Set<CellPosition> cells,
  Set<CellPosition> partnerCells,
  bool Function(CellPosition cell, CellPosition partnerCell) holds,
) => {
  for (final cell in cells)
    if (!partnerCells.any(
      (partnerCell) =>
          partnerCell.row != cell.row &&
          partnerCell.column != cell.column &&
          holds(cell, partnerCell),
    ))
      cell,
};
