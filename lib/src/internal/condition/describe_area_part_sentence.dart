import '../../domain/condition/text_segment.dart';
import '../../domain/gender.dart';

// A unique clue compares all areas, so it names any area, not the owner's.
List<TextSegment> describeAreaPartSentence({
  required Gender ownerGender,
  required bool isUnique,
  required bool isNegated,
  required List<TextSegment> areaPart,
}) => [
  TextSegment.plain('${ownerGender.pronoun} war '),
  if (isUnique) ...const [
    TextSegment.plain('die '),
    TextSegment.bold('einzige'),
    TextSegment.plain(' Person, die '),
  ],
  if (isNegated) ...const [TextSegment.bold('nicht'), TextSegment.plain(' ')],
  ...areaPart,
  TextSegment.plain(' ${isUnique ? 'eines' : ownerGender.possessiveGenitive} '),
  const TextSegment.bold('Bereichs'),
  if (isUnique) const TextSegment.plain(' war'),
];
