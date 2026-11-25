import 'character_options.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'exclusion_collector.dart';
import 'solver_context.dart';

const _victimAreaSuspectCount = 1;

/// Keeps the victim's area to exactly the victim and one suspect: the victim
/// stays out of areas that no suspect or several suspects must end up in,
/// and an area that must hold the victim admits only its one suspect.
final class VictimAreaRule implements DeductionRule {
  /// Creates the rule.
  const VictimAreaRule();

  @override
  String get name => 'Opfer und Mörder';

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) {
    final victim = context.victim;
    if (victim == null) return const [];
    final collector = ExclusionCollector(context, options);
    final victimCells = options[victim.id] ?? {};
    final suspectOptions = {
      for (final MapEntry(key: characterId, value: cells) in options.entries)
        if (characterId != victim.id) characterId: cells,
    };
    for (final areaCells in context.mapFacts.areaCells) {
      final victimCellsInArea = victimCells.intersection(areaCells);
      if (victimCellsInArea.isEmpty) continue;
      final reachingSuspectIds = [
        for (final MapEntry(key: suspectId, value: cells)
            in suspectOptions.entries)
          if (cells.any(areaCells.contains)) suspectId,
      ];
      final confinedSuspectIds = reachingSuspectIds
          .where(
            (suspectId) =>
                areaCells.containsAll(suspectOptions[suspectId] ?? {}),
          )
          .toList();
      if (reachingSuspectIds.isEmpty ||
          confinedSuspectIds.length > _victimAreaSuspectCount) {
        collector.exclude(victim.id, victimCellsInArea);
        continue;
      }
      if (victimCellsInArea.length < victimCells.length) continue;
      if (confinedSuspectIds.length == _victimAreaSuspectCount) {
        for (final suspectId in suspectOptions.keys) {
          if (confinedSuspectIds.contains(suspectId)) continue;
          collector.exclude(suspectId, areaCells);
        }
      }
      if (reachingSuspectIds.length == _victimAreaSuspectCount) {
        final murdererId = reachingSuspectIds.single;
        collector.exclude(
          murdererId,
          (suspectOptions[murdererId] ?? {}).difference(areaCells),
        );
      }
    }
    return collector.toDeductions();
  }
}
