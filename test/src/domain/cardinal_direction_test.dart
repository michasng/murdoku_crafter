import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';

void main() {
  group('CardinalDirection', () {
    test('when rotated clockwise, then it cycles north, east, south, west', () {
      expect(CardinalDirection.north.rotatedClockwise, CardinalDirection.east);
      expect(CardinalDirection.east.rotatedClockwise, CardinalDirection.south);
      expect(CardinalDirection.south.rotatedClockwise, CardinalDirection.west);
      expect(CardinalDirection.west.rotatedClockwise, CardinalDirection.north);
    });

    test('when rotated counter-clockwise, then it cycles north, west, south, '
        'east', () {
      expect(
        CardinalDirection.north.rotatedCounterClockwise,
        CardinalDirection.west,
      );
      expect(
        CardinalDirection.west.rotatedCounterClockwise,
        CardinalDirection.south,
      );
      expect(
        CardinalDirection.south.rotatedCounterClockwise,
        CardinalDirection.east,
      );
      expect(
        CardinalDirection.east.rotatedCounterClockwise,
        CardinalDirection.north,
      );
    });
  });
}
