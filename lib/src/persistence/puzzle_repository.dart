import '../domain/index.dart';
import 'unreadable_puzzle.dart';

abstract interface class PuzzleRepository {
  Future<List<Puzzle>> listPuzzles();

  Future<List<UnreadablePuzzle>> listUnreadablePuzzles();

  Future<List<PuzzleGroup>> listGroups();

  Future<List<TopLevelOrderEntry>> listTopLevelOrder();

  Future<Puzzle?> getPuzzle(String id);

  Future<void> savePuzzle(Puzzle puzzle);

  Future<void> saveUnreadablePuzzle(UnreadablePuzzle puzzle);

  Future<void> saveGroup(PuzzleGroup group);

  Future<void> deleteGroup(String id);

  Future<void> savePuzzleOrder(List<String> ids);

  Future<void> saveTopLevelOrder(List<TopLevelOrderEntry> entries);

  Future<void> deletePuzzle(String id);
}
