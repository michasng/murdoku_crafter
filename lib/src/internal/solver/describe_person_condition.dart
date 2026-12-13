import '../../domain/index.dart';
import '../condition/merge_text_segments.dart';

List<TextSegment> describePersonCondition(
  Character character,
  Condition condition,
  List<Character> characters,
) => mergeTextSegments([
  TextSegment.bold(character.name),
  const TextSegment.plain(': '),
  ...condition.describe(owner: character, characters: characters),
]);
