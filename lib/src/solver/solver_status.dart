/// How many solutions the solver found for a puzzle.
enum SolverStatus {
  /// Exactly one solution: the puzzle is valid.
  unique,

  /// At least two solutions.
  multiple,

  /// No solution.
  none,
}
