import '../domain/index.dart';
import 'solver_step_kind.dart';

final class SolverStep {
  const SolverStep({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.personId,
    required this.cells,
    required this.optionsByPersonId,
    this.excludedCellsByPersonId = const {},
    this.premises = const [],
    this.difficultyWeight = 0,
  });

  final SolverStepKind kind;

  final List<TextSegment> title;

  // Omits cell coordinates; the affected cells are given separately.
  final List<TextSegment> subtitle;

  final int? personId;

  final Set<CellPosition> cells;

  final Map<int, Set<CellPosition>> optionsByPersonId;

  final Map<int, Set<CellPosition>> excludedCellsByPersonId;

  final List<SolverStep> premises;

  final int difficultyWeight;
}
