import '../../domain/condition/text_segment.dart';
import '../../domain/gender.dart';

List<TextSegment> describeSentence({
  required Gender ownerGender,
  required bool isUnique,
  required bool isNegated,
  required List<TextSegment> predicate,
  String uniqueLink = ' ',
}) => [
  TextSegment.plain('${ownerGender.pronoun} war '),
  if (isUnique) ...[
    const TextSegment.plain('die '),
    const TextSegment.bold('einzige'),
    TextSegment.plain(' Person$uniqueLink'),
  ],
  if (isNegated) ...const [TextSegment.bold('nicht'), TextSegment.plain(' ')],
  ...predicate,
];
