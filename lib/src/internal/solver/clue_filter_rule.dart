import '../../domain/index.dart';
import 'character_options.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'exclusion_collector.dart';
import 'solver_context.dart';

/// Rules out the cells where a character's own clue cannot hold, including
/// directions relative to the referenced character's options.
final class ClueFilterRule implements DeductionRule {
  /// Creates the rule.
  const ClueFilterRule();

  @override
  String get name => 'Hinweis';

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) {
    final collector = ExclusionCollector(context, options);
    for (final character in context.characters) {
      final clue = character.clue;
      if (clue is DirectionClue) {
        collector.excludeUnsupportedPairs(
          character.id,
          clue.characterId,
          (cell, referencedCell) => switch (clue.direction) {
            CardinalDirection.north => cell.row < referencedCell.row,
            CardinalDirection.south => cell.row > referencedCell.row,
            CardinalDirection.west => cell.column < referencedCell.column,
            CardinalDirection.east => cell.column > referencedCell.column,
          },
        );
        continue;
      }
      collector.exclude(character.id, [
        for (final cell in options[character.id] ?? <CellPosition>{})
          if (!_holdsOwnCondition(context, cell, clue)) cell,
      ]);
    }
    return collector.toDeductions();
  }

  bool _holdsOwnCondition(
    SolverContext context,
    CellPosition cell,
    Clue? clue,
  ) => switch (clue) {
    BesideClue(:final objectType) => context.mapFacts.isBesideObject(
      cell,
      objectType,
    ),
    OnClue(:final objectType) =>
      context.puzzle.cellAt(cell).objectType == objectType,
    InRowClue(:final row) => cell.row == row,
    InColumnClue(:final column) => cell.column == column,
    DirectionClue() || AloneClue() || AloneWithClue() || null => true,
  };
}
