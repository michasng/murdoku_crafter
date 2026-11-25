/// What a solver step did.
enum SolverStepKind {
  /// A rule ruled out cells for a character.
  deduction,

  /// A character with a single cell left was placed on it.
  placement,

  /// A character was placed on a cell by assumption ("Annahme").
  guess,

  /// A cell was ruled out because assuming a character on it led to a
  /// contradiction ("Hypothese").
  hypothesis,

  /// An assumption was taken back after exploring it.
  undo,

  /// A character had no cell left, so the current branch has no solution.
  contradiction,

  /// Every character has exactly one cell left, forming a solution.
  solution,
}
