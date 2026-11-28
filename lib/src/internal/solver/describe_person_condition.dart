import '../../domain/index.dart';
import '../condition/merge_text_segments.dart';

/// The condition as the clue of [character] reads it: the person's name in
/// bold, then their pronoun-prefixed sentence, e.g.
/// "**Anton**: Er war in einer **Ecke**".
List<TextSegment> describePersonCondition(
  Character character,
  Condition condition,
  List<Character> characters,
) => mergeTextSegments([
  TextSegment.bold(character.name),
  const TextSegment.plain(': '),
  ...condition.describe(owner: character, characters: characters),
]);
