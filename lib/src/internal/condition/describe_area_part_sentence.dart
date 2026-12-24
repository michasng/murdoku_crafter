import '../../domain/condition/text_segment.dart';
import '../../domain/gender.dart';
import 'describe_sentence.dart';

// A unique clue compares all areas, so it names any area, not the owner's.
List<TextSegment> describeAreaPartSentence({
  required Gender ownerGender,
  required bool isUnique,
  required bool isNegated,
  required List<TextSegment> areaPart,
}) => describeSentence(
  ownerGender: ownerGender,
  isUnique: isUnique,
  isNegated: isNegated,
  uniqueLink: ', die ',
  predicate: [
    ...areaPart,
    TextSegment.plain(
      ' ${isUnique ? 'eines' : ownerGender.possessiveGenitive} ',
    ),
    const TextSegment.bold('Bereichs'),
    if (isUnique) const TextSegment.plain(' war'),
  ],
);
