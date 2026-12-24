import '../../domain/cell_position.dart';
import '../../domain/person_options.dart';

Set<CellPosition> candidateCells(
  PersonOptions options,
  int personId,
  CellPosition cell,
) => {
  for (final candidate in options[personId] ?? const <CellPosition>{})
    if (candidate.row != cell.row && candidate.column != cell.column) candidate,
};
