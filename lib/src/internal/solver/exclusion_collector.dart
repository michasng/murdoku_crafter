import '../../domain/index.dart';
import 'build_deductions.dart';
import 'character_options.dart';
import 'deduction.dart';
import 'find_unsupported_cells.dart';
import 'solver_context.dart';

/// Gathers the cells a rule rules out per character and turns them into
/// deductions.
final class ExclusionCollector {
  /// Creates a collector for [context]'s characters with [options].
  ExclusionCollector(this.context, this.options);

  /// The puzzle being solved and its facts.
  final SolverContext context;

  /// The cells each character can still be on.
  final CharacterOptions options;

  final Map<int, Set<CellPosition>> _excludedCellsByCharacterId = {};

  /// Rules out [cells] for the character with [characterId].
  void exclude(int characterId, Iterable<CellPosition> cells) =>
      _excludedCellsByCharacterId
          .putIfAbsent(characterId, () => {})
          .addAll(cells);

  /// Rules out each option of either character for which no option of the
  /// other one satisfies [holds], given as (first cell, second cell).
  void excludeUnsupportedPairs(
    int firstCharacterId,
    int secondCharacterId,
    bool Function(CellPosition firstCell, CellPosition secondCell) holds,
  ) {
    final firstCells = options[firstCharacterId] ?? {};
    final secondCells = options[secondCharacterId] ?? {};
    exclude(
      firstCharacterId,
      findUnsupportedCells(firstCells, secondCells, holds),
    );
    exclude(
      secondCharacterId,
      findUnsupportedCells(
        secondCells,
        firstCells,
        (secondCell, firstCell) => holds(firstCell, secondCell),
      ),
    );
  }

  /// One deduction per character that loses at least one option.
  List<Deduction> toDeductions() =>
      buildDeductions(context, options, _excludedCellsByCharacterId);
}
