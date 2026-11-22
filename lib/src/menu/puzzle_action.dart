/// An action the menu offers for one puzzle.
enum PuzzleAction {
  /// Starts a fresh game of the puzzle; offered only for valid puzzles.
  play,

  /// Opens the puzzle in the editor.
  edit,

  /// Saves the puzzle as a JSON file.
  download,

  /// Prints the puzzle; offered only for valid puzzles.
  print,

  /// Removes the puzzle from storage.
  delete,
}
