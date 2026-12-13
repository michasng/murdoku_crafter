import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/condition/text_segment.dart';
import 'package:murdoku_crafter/src/internal/condition/join_german_segments.dart';

void main() {
  group('joinGermanSegments', () {
    const first = [TextSegment.bold('A')];
    const second = [TextSegment.bold('B')];
    const third = [TextSegment.bold('C')];

    test('given one item, then it stays as it is', () {
      expect(joinGermanSegments(const [first], conjunction: 'und'), first);
    });

    test('given two items, then they are joined by the conjunction', () {
      expect(joinGermanSegments(const [first, second], conjunction: 'oder'), [
        first.single,
        const TextSegment.plain(' oder '),
        second.single,
      ]);
    });

    test('given three items, then commas precede the conjunction', () {
      expect(
        joinGermanSegments(const [first, second, third], conjunction: 'und'),
        [
          first.single,
          const TextSegment.plain(', '),
          second.single,
          const TextSegment.plain(' und '),
          third.single,
        ],
      );
    });
  });
}
