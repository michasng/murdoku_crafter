import '../../domain/condition/text_segment.dart';

/// [items] listed in German: separated by commas, the last one introduced by
/// [conjunction], e.g. "A, B und C".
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
