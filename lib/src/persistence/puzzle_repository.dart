import '../domain/index.dart';
import 'unreadable_puzzle.dart';

abstract interface class PuzzleRepository {
  Future<List<Puzzle>> listPuzzles();

  Future<List<UnreadablePuzzle>> listUnreadablePuzzles();

  Future<Puzzle?> getPuzzle(String id);

  Future<void> savePuzzle(Puzzle puzzle);

  Future<void> saveUnreadablePuzzle(UnreadablePuzzle puzzle);

  Future<void> savePuzzleOrder(List<String> ids);

  Future<void> deletePuzzle(String id);
}
