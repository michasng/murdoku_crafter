import '../../domain/condition/text_segment.dart';

/// The sentence "War [die einzige Person] [nicht] [predicate]" as segments,
/// without the final period.
List<TextSegment> describeSentence({
  required bool isUnique,
  required bool isNegated,
  required List<TextSegment> predicate,
}) => [
  const TextSegment.plain('War '),
  if (isUnique) ...const [
    TextSegment.plain('die '),
    TextSegment.bold('einzige'),
    TextSegment.plain(' Person '),
  ],
  if (isNegated) ...const [TextSegment.bold('nicht'), TextSegment.plain(' ')],
  ...predicate,
];
