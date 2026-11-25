import 'package:collection/collection.dart';

import '../../domain/index.dart';

/// What solver rules look up repeatedly: the map facts and the characters.
final class SolverContext {
  /// Collects the facts about [puzzle].
  SolverContext(this.puzzle) : mapFacts = MapFacts(puzzle);

  /// The puzzle being solved.
  final Puzzle puzzle;

  /// The facts about the puzzle's map.
  final MapFacts mapFacts;

  /// The characters to place.
  List<Character> get characters => puzzle.characters;

  /// The victim, if the puzzle has one.
  Character? get victim =>
      characters.firstWhereOrNull((character) => character.isVictim);

  /// The name of the character with [characterId].
  String nameOf(int characterId) =>
      characters.firstWhere((character) => character.id == characterId).name;
}
