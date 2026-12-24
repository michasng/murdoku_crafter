import '../../domain/index.dart';

final class SolverContext {
  SolverContext(this.puzzle) : mapFacts = GridFacts(puzzle);

  final Puzzle puzzle;

  final GridFacts mapFacts;

  List<Character> get characters => puzzle.characters;

  String nameOf(int characterId) =>
      characters.firstWhere((character) => character.id == characterId).name;
}
