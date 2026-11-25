import '../../domain/cell_position.dart';
import '../../domain/character_options.dart';

/// The cells the character with [characterId] can still be on while another
/// character stands on [cell], so not in its row or column.
Set<CellPosition> candidateCells(
  CharacterOptions options,
  int characterId,
  CellPosition cell,
) => {
  for (final candidate in options[characterId] ?? const <CellPosition>{})
    if (candidate.row != cell.row && candidate.column != cell.column) candidate,
};
