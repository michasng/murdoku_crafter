import '../../domain/index.dart';
import '../condition/merge_text_segments.dart';

/// The condition as a past-tense statement about the person called [name],
/// e.g. "**Anton** war in einer **Ecke**".
List<TextSegment> describePersonCondition(
  String name,
  Condition condition,
  List<Character> characters,
) {
  final sentence = condition.describe(characters: characters);
  final first = sentence.first.text;
  return mergeTextSegments([
    TextSegment.bold(name),
    TextSegment.plain(
      ' ${first.substring(0, 1).toLowerCase()}'
      '${first.substring(1)}',
    ),
    ...sentence.skip(1),
  ]);
}
