import '../domain/index.dart';

/// Stores puzzles on the device.
abstract interface class PuzzleRepository {
  /// All stored puzzles, sorted by name.
  Future<List<Puzzle>> listPuzzles();

  /// The stored puzzle with [id], or `null` if there is none.
  Future<Puzzle?> getPuzzle(String id);

  /// Stores [puzzle], replacing any stored puzzle with the same ID.
  Future<void> savePuzzle(Puzzle puzzle);

  /// Removes the stored puzzle with [id], if any.
  Future<void> deletePuzzle(String id);
}
