import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/persistence/index.dart';

/// An in-memory [PuzzleRepository] for tests.
class PuzzleRepositoryFake implements PuzzleRepository {
  final Map<String, Puzzle> puzzlesById = {};

  @override
  Future<List<Puzzle>> listPuzzles() async =>
      puzzlesById.values.toList()
        ..sort((first, second) => first.name.compareTo(second.name));

  @override
  Future<Puzzle?> getPuzzle(String id) async => puzzlesById[id];

  @override
  Future<void> savePuzzle(Puzzle puzzle) async =>
      puzzlesById[puzzle.id] = puzzle;

  @override
  Future<void> deletePuzzle(String id) async => puzzlesById.remove(id);
}
