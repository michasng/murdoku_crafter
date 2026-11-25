import '../../domain/index.dart';
import 'build_deductions.dart';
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

  final Map<int, Set<int>> _readCharacterIdsByCharacterId = {};

  /// Rules out [cells] for the character with [characterId], having read the
  /// options of [readCharacterIds].
  void exclude(
    int characterId,
    Iterable<CellPosition> cells, {
    Iterable<int> readCharacterIds = const [],
  }) {
    _excludedCellsByCharacterId
        .putIfAbsent(characterId, () => {})
        .addAll(cells);
    _readCharacterIdsByCharacterId
        .putIfAbsent(characterId, () => {})
        .addAll(readCharacterIds);
  }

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
  List<Deduction> toDeductions() => buildDeductions(
    context,
    options,
    _excludedCellsByCharacterId,
    _readCharacterIdsByCharacterId,
  );
}
