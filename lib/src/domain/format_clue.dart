import '../internal/condition/merge_text_segments.dart';
import 'character.dart';
import 'clue/clue.dart';
import 'condition/text_segment.dart';

const _noClueText = 'Kein Hinweis';
const _sentenceSeparator = '. ';
const _sentenceEnd = '.';

/// The German text of [clue] as plain and bold segments, one sentence per
/// condition, as it applies to its [owner], naming referenced characters from
/// [characters]; "Kein Hinweis" without conditions.
List<TextSegment> formatClue(
  Clue clue, {
  required Character owner,
  required List<Character> characters,
}) {
  if (clue.conditions.isEmpty) return const [TextSegment.plain(_noClueText)];
  return mergeTextSegments([
    for (final (index, condition) in clue.conditions.indexed) ...[
      if (index > 0) const TextSegment.plain(_sentenceSeparator),
      ...condition.describe(owner: owner, characters: characters),
    ],
    const TextSegment.plain(_sentenceEnd),
  ]);
}
