import '../domain/index.dart';
import 'outdated_puzzle.dart';

abstract interface class PuzzleRepository {
  Future<List<Puzzle>> listPuzzles();

  Future<List<OutdatedPuzzle>> listOutdatedPuzzles();

  Future<Puzzle?> getPuzzle(String id);

  Future<void> savePuzzle(Puzzle puzzle);

  Future<void> saveOutdatedPuzzle(OutdatedPuzzle puzzle);

  Future<void> savePuzzleOrder(List<String> ids);

  Future<void> deletePuzzle(String id);
}
