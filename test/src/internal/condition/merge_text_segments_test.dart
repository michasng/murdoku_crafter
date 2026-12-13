import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/condition/text_segment.dart';
import 'package:murdoku_crafter/src/internal/condition/merge_text_segments.dart';

void main() {
  group('mergeTextSegments', () {
    test('given neighbors of the same style, then they are merged', () {
      final merged = mergeTextSegments(const [
        TextSegment.plain('War '),
        TextSegment.plain('nicht '),
        TextSegment.bold('neben'),
        TextSegment.bold(' einer'),
      ]);

      expect(merged, const [
        TextSegment.plain('War nicht '),
        TextSegment.bold('neben einer'),
      ]);
    });

    test('given alternating styles, then nothing is merged', () {
      const segments = [
        TextSegment.plain('a'),
        TextSegment.bold('b'),
        TextSegment.plain('c'),
      ];

      expect(mergeTextSegments(segments), segments);
    });

    test('given no segments, then the result is empty', () {
      expect(mergeTextSegments(const []), isEmpty);
    });
  });
}
