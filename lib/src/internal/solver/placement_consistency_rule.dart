import 'build_deductions.dart';
import 'character_options.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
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
    return buildDeductions(context, options, {
      for (final MapEntry(key: characterId, value: cells) in options.entries)
        characterId: {
          for (final cell in cells)
            if (!isPlacementConsistent(context, {
              ...placements,
              characterId: cell,
            }))
              cell,
        },
    });
  }
}
