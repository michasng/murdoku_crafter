import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/persistence/index.dart';

class PuzzleRepositoryFake implements PuzzleRepository {
  final Map<String, Puzzle> puzzlesById = {};

  final Map<String, OutdatedPuzzle> outdatedPuzzlesById = {};

  List<String> order = [];

  @override
  Future<List<OutdatedPuzzle>> listOutdatedPuzzles() async =>
      outdatedPuzzlesById.values.toList();

  @override
  Future<void> saveOutdatedPuzzle(OutdatedPuzzle puzzle) async =>
      outdatedPuzzlesById[puzzle.id] = puzzle;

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
  Future<void> savePuzzle(Puzzle puzzle) async =>
      puzzlesById[puzzle.id] = puzzle;

  @override
  Future<void> savePuzzleOrder(List<String> ids) async => order = ids;

  @override
  Future<void> deletePuzzle(String id) async {
    puzzlesById.remove(id);
    outdatedPuzzlesById.remove(id);
  }
}
