import '../../domain/cell_position.dart';
import '../../domain/character_options.dart';

Set<CellPosition> candidateCells(
  CharacterOptions options,
  int characterId,
  CellPosition cell,
) => {
  for (final candidate in options[characterId] ?? const <CellPosition>{})
    if (candidate.row != cell.row && candidate.column != cell.column) candidate,
};
