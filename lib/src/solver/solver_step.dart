import '../domain/index.dart';
import 'solver_step_kind.dart';

final class SolverStep {
  const SolverStep({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.characterId,
    required this.cells,
    required this.optionsByCharacterId,
    this.excludedCellsByCharacterId = const {},
    this.premises = const [],
    this.difficultyWeight = 0,
  });

  final SolverStepKind kind;

  final List<TextSegment> title;

  // Omits cell coordinates; the affected cells are given separately.
  final List<TextSegment> subtitle;

  final int? characterId;

  final Set<CellPosition> cells;

  final Map<int, Set<CellPosition>> optionsByCharacterId;

  final Map<int, Set<CellPosition>> excludedCellsByCharacterId;

  final List<SolverStep> premises;

  final int difficultyWeight;
}
