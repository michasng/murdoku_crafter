import '../../domain/index.dart';
import 'character_options.dart';
import 'deduction.dart';
import 'describe_exclusion.dart';
import 'solver_context.dart';

/// One deduction per character in [excludedCellsByCharacterId] that rules
/// out at least one of the character's [options].
List<Deduction> buildDeductions(
  SolverContext context,
  CharacterOptions options,
  Map<int, Set<CellPosition>> excludedCellsByCharacterId,
) => [
  for (final MapEntry(key: characterId, value: excludedCells)
      in excludedCellsByCharacterId.entries)
    if (options[characterId] case final cells?)
      if (cells.intersection(excludedCells) case final ruledOutCells
          when ruledOutCells.isNotEmpty)
        Deduction(
          characterId: characterId,
          excludedCells: ruledOutCells,
          description: describeExclusion(
            context.nameOf(characterId),
            ruledOutCells,
            cells.difference(ruledOutCells),
          ),
        ),
];
