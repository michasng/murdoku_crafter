/// Whether a puzzle has been verified to have exactly one solution.
enum PuzzleStatus {
  /// Not verified since the last edit.
  unchecked,

  /// Verified to have exactly one solution.
  valid,

  /// Verified to have no or several solutions.
  invalid,
}
