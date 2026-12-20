import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/persistence/index.dart';

class PuzzleRepositoryFake implements PuzzleRepository {
  final Map<String, Puzzle> puzzlesById = {};

  final Map<String, UnreadablePuzzle> unreadablePuzzlesById = {};

  List<String> order = [];

  Object? saveFailure;

  @override
  Future<List<UnreadablePuzzle>> listUnreadablePuzzles() async =>
      unreadablePuzzlesById.values.toList();

  @override
  Future<void> saveUnreadablePuzzle(UnreadablePuzzle puzzle) async =>
      unreadablePuzzlesById[puzzle.id] = puzzle;

  @override
  Future<List<Puzzle>> listPuzzles() async {
    final alphabetical = puzzlesById.values.toList()
      ..sort((first, second) => first.name.compareTo(second.name));
    int positionOf(Puzzle puzzle) {
      final index = order.indexOf(puzzle.id);
      return index == -1 ? order.length : index;
    }

    return alphabetical..sort(
      (first, second) => positionOf(first).compareTo(positionOf(second)),
    );
  }

  @override
  Future<Puzzle?> getPuzzle(String id) async => puzzlesById[id];

  @override
  Future<void> savePuzzle(Puzzle puzzle) async {
    if (saveFailure case final failure?) throw failure;
    puzzlesById[puzzle.id] = puzzle;
  }

  @override
  Future<void> savePuzzleOrder(List<String> ids) async => order = ids;

  @override
  Future<void> deletePuzzle(String id) async {
    puzzlesById.remove(id);
    unreadablePuzzlesById.remove(id);
  }
}
