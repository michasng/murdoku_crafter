import '../../domain/index.dart';

/// The cells of [occupiableCells] sharing a row or column with every cell of
/// [options], so they are blocked wherever the character ends up.
Set<CellPosition> findCellsBlockedByEveryOption(
  List<CellPosition> occupiableCells,
  Set<CellPosition> options,
) => {
  for (final cell in occupiableCells)
    if (options.every(
      (option) => option.row == cell.row || option.column == cell.column,
    ))
      cell,
};
