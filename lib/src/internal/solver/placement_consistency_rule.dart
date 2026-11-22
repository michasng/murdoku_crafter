import '../../domain/index.dart';
import 'character_options.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'format_cell_position.dart';
import 'is_placement_consistent.dart';
import 'solver_context.dart';

/// Rules out each cell where a character would break a rule or clue together
/// with the characters that have only one cell left.
final class PlacementConsistencyRule implements DeductionRule {
  /// Creates the rule.
  const PlacementConsistencyRule();

  @override
  String get name => 'Platzierungen und Hinweise';

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) {
    final placements = {
      for (final MapEntry(key: characterId, value: cells) in options.entries)
        if (cells.length == 1) characterId: cells.single,
    };
    return [
      for (final MapEntry(key: characterId, value: cells) in options.entries)
        if (_inconsistentCells(context, placements, characterId, cells)
            case final excludedCells when excludedCells.isNotEmpty)
          Deduction(
            characterId: characterId,
            excludedCells: excludedCells,
            description: _describe(
              context.nameOf(characterId),
              excludedCells,
              cells.difference(excludedCells),
            ),
          ),
    ];
  }

  Set<CellPosition> _inconsistentCells(
    SolverContext context,
    Map<int, CellPosition> placements,
    int characterId,
    Set<CellPosition> cells,
  ) => {
    for (final cell in cells)
      if (!isPlacementConsistent(context, {...placements, characterId: cell}))
        cell,
  };

  String _describe(
    String name,
    Set<CellPosition> excludedCells,
    Set<CellPosition> remainingCells,
  ) {
    if (remainingCells.length == 1) {
      return '$name: nur Feld ${formatCellPosition(remainingCells.single)} '
          'möglich';
    }
    final cellsText = excludedCells.map(formatCellPosition).join(', ');
    if (excludedCells.length == 1) {
      return '$name: Feld $cellsText ausgeschlossen';
    }
    return '$name: Felder $cellsText ausgeschlossen';
  }
}
