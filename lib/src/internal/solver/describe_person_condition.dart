import '../../domain/index.dart';
import '../condition/merge_text_segments.dart';

List<TextSegment> describePersonCondition(
  Person person,
  Condition condition,
  List<Person> persons,
) => mergeTextSegments([
  TextSegment.bold(person.name),
  const TextSegment.plain(': '),
  ...condition.describe(owner: person, persons: persons),
]);
