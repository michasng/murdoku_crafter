/// What a solver step did.
enum SolverStepKind {
  /// A rule ruled out cells for a character.
  deduction,

  /// A character was placed on a cell by assumption ("Annahme").
  guess,

  /// An assumption was taken back after exploring it.
  undo,

  /// A character had no cell left, so the current branch has no solution.
  contradiction,

  /// Every character has exactly one cell left, forming a solution.
  solution,
}
