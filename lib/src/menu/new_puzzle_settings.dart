/// The name and canvas size entered for a new puzzle.
final class NewPuzzleSettings {
  /// Creates the settings.
  const NewPuzzleSettings({
    required this.name,
    required this.columnCount,
    required this.rowCount,
  });

  /// The puzzle name.
  final String name;

  /// The number of columns of the canvas.
  final int columnCount;

  /// The number of rows of the canvas.
  final int rowCount;
}
