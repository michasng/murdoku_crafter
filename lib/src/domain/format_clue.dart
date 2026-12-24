import '../internal/condition/merge_text_segments.dart';
import 'clue/clue.dart';
import 'condition/text_segment.dart';
import 'person.dart';

List<TextSegment> formatClue(
  Clue clue, {
  required Person owner,
  required List<Person> persons,
}) {
  if (clue.conditions.isEmpty) return const [TextSegment.plain('Kein Hinweis')];
  return mergeTextSegments([
    for (final (index, condition) in clue.conditions.indexed) ...[
      if (index > 0) const TextSegment.plain('. '),
      ...condition.describe(owner: owner, persons: persons),
    ],
    const TextSegment.plain('.'),
  ]);
}
