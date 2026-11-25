import '../../domain/index.dart';
import 'character_options.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'exclusion_collector.dart';
import 'solver_context.dart';

/// Rules out, for everyone else, the cells meeting the condition of a
/// character who is the only person on or beside an object.
final class OnlyPersonRule implements DeductionRule {
  /// Creates the rule.
  const OnlyPersonRule();

  @override
  String get name => 'Einzige Person';

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) {
    final collector = ExclusionCollector(context, options);
    for (final character in context.characters) {
      final condition = _onlyPersonCondition(context, character.clue);
      if (condition == null) continue;
      for (final MapEntry(key: otherId, value: cells) in options.entries) {
        if (otherId == character.id) continue;
        collector.exclude(otherId, cells.where(condition));
      }
    }
    return collector.toDeductions();
  }

  bool Function(CellPosition cell)? _onlyPersonCondition(
    SolverContext context,
    Clue? clue,
  ) => switch (clue) {
    BesideClue(:final objectType, isOnlyPerson: true) => (
      cell,
    ) => context.mapFacts.isBesideObject(cell, objectType),
    OnClue(:final objectType, isOnlyPerson: true) => (
      cell,
    ) => context.puzzle.cellAt(cell).objectType == objectType,
    _ => null,
  };
}
