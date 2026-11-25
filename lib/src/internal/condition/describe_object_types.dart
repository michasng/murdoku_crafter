import '../../domain/condition/text_segment.dart';
import '../../domain/object_type.dart';
import 'join_german_segments.dart';

/// The object types with indefinite dative articles and bold nouns, joined by
/// [conjunction], e.g. "einem **Stuhl** oder einer **Pflanze**".
List<TextSegment> describeObjectTypes(
  Iterable<ObjectType> objectTypes, {
  required String conjunction,
}) => joinGermanSegments([
  for (final objectType in objectTypes)
    [
      TextSegment.plain('${objectType.gender.indefiniteDativeArticle} '),
      TextSegment.bold(objectType.germanNoun),
    ],
], conjunction: conjunction);
