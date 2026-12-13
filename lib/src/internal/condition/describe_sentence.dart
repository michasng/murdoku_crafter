import '../../domain/condition/text_segment.dart';
import '../../domain/gender.dart';

List<TextSegment> describeSentence({
  required Gender ownerGender,
  required bool isUnique,
  required bool isNegated,
  required List<TextSegment> predicate,
}) => [
  TextSegment.plain('${ownerGender.pronoun} war '),
  if (isUnique) ...const [
    TextSegment.plain('die '),
    TextSegment.bold('einzige'),
    TextSegment.plain(' Person '),
  ],
  if (isNegated) ...const [TextSegment.bold('nicht'), TextSegment.plain(' ')],
  ...predicate,
];
