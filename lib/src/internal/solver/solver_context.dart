import '../../domain/index.dart';

final class SolverContext {
  SolverContext(this.puzzle) : mapFacts = MapFacts(puzzle);

  final Puzzle puzzle;

  final MapFacts mapFacts;

  List<Character> get characters => puzzle.characters;

  String nameOf(int characterId) =>
      characters.firstWhere((character) => character.id == characterId).name;
}
