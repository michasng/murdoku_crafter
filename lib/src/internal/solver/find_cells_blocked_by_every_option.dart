import '../../domain/index.dart';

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
