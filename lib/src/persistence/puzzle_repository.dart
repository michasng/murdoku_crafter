import '../domain/index.dart';

abstract interface class PuzzleRepository {
  Future<List<Puzzle>> listPuzzles();

  Future<Puzzle?> getPuzzle(String id);

  Future<void> savePuzzle(Puzzle puzzle);

  Future<void> savePuzzleOrder(List<String> ids);

  Future<void> deletePuzzle(String id);
}
