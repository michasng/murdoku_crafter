import '../../domain/condition/text_segment.dart';

/// [segments] with neighbors of the same style merged into one.
List<TextSegment> mergeTextSegments(List<TextSegment> segments) {
  final merged = <TextSegment>[];
  for (final segment in segments) {
    if (merged.isNotEmpty && merged.last.isBold == segment.isBold) {
      final last = merged.removeLast();
      merged.add(
        segment.isBold
            ? TextSegment.bold(last.text + segment.text)
            : TextSegment.plain(last.text + segment.text),
      );
      continue;
    }
    merged.add(segment);
  }
  return merged;
}
