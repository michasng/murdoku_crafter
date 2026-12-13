import '../../domain/condition/text_segment.dart';

List<TextSegment> joinGermanSegments(
  List<List<TextSegment>> items, {
  required String conjunction,
}) => [
  for (final (index, item) in items.indexed) ...[
    if (index > 0 && index == items.length - 1)
      TextSegment.plain(' $conjunction ')
    else if (index > 0)
      const TextSegment.plain(', '),
    ...item,
  ],
];
