import '../../domain/index.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'exclusion_collector.dart';
import 'read_tracking_options.dart';
import 'solver_context.dart';

const _difficultyWeight = 2;

/// Rules out, for everyone else, the cells where a unique condition of a
/// person certainly holds.
final class UniqueRule implements DeductionRule {
  /// Creates the rule.
  const UniqueRule();

  @override
  String get name => 'Einzige Person';

  @override
  int get difficultyWeight => _difficultyWeight;

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) {
    final collector = ExclusionCollector(context, options);
    for (final character in context.characters) {
      for (final condition in character.clue.conditions) {
        if (!condition.isUnique) continue;
        for (final other in context.characters) {
          if (other.id == character.id) continue;
          final trackedOptions = ReadTrackingOptions(options);
          collector.exclude(other.id, [
            for (final cell in options[other.id] ?? const <CellPosition>{})
              if (condition.evaluate(
                    owner: other,
                    cell: cell,
                    mapFacts: context.mapFacts,
                    options: trackedOptions,
                  ) ==
                  Truth.yes)
                cell,
          ], readCharacterIds: trackedOptions.readCharacterIds);
        }
      }
    }
    return collector.toDeductions();
  }
}
