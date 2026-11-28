import '../domain/index.dart';
import 'solver_step_kind.dart';

/// One step the solver took, for replaying its reasoning.
final class SolverStep {
  /// Creates a step.
  const SolverStep({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.characterId,
    required this.cells,
    required this.optionsByCharacterId,
    this.premises = const [],
    this.difficultyWeight = 0,
  });

  /// What the step did.
  final SolverStepKind kind;

  /// What the step found out, e.g. "**Anton**: Er war in einer Ecke".
  final List<TextSegment> title;

  /// A brief explanation of the deduction, without cell coordinates.
  final List<TextSegment> subtitle;

  /// The ID of the affected character, if any.
  final int? characterId;

  /// The affected cells.
  final Set<CellPosition> cells;

  /// The cells each character can still be on after this step, keyed by
  /// character ID.
  final Map<int, Set<CellPosition>> optionsByCharacterId;

  /// The earlier steps whose exclusions this step relies on.
  final List<SolverStep> premises;

  /// How much this step adds to the puzzle's difficulty.
  final int difficultyWeight;
}
