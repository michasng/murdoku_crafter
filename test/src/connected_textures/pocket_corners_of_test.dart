import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/connected_textures/index.dart';
import 'package:murdoku_maker/src/domain/index.dart';

void main() {
  group('pocketCornersOf', () {
    test('given the two sides flanking a corner connected, then exactly '
        'that corner can hold a pocket', () {
      expect(
        pocketCornersOf({CardinalDirection.north, CardinalDirection.east}),
        {CellCorner.northEast},
      );
      expect(
        pocketCornersOf({CardinalDirection.east, CardinalDirection.south}),
        {CellCorner.southEast},
      );
      expect(
        pocketCornersOf({CardinalDirection.south, CardinalDirection.west}),
        {CellCorner.southWest},
      );
      expect(
        pocketCornersOf({CardinalDirection.west, CardinalDirection.north}),
        {CellCorner.northWest},
      );
    });

    test('given only one connected side, then no corner can hold a pocket', () {
      for (final side in CardinalDirection.values) {
        expect(pocketCornersOf({side}), isEmpty);
      }
    });

    test('given no connected sides, then no corner can hold a pocket', () {
      expect(pocketCornersOf(const <CardinalDirection>{}), isEmpty);
    });

    test('given two opposite connected sides, then no corner can hold a '
        'pocket', () {
      expect(
        pocketCornersOf({CardinalDirection.north, CardinalDirection.south}),
        isEmpty,
      );
      expect(
        pocketCornersOf({CardinalDirection.east, CardinalDirection.west}),
        isEmpty,
      );
    });

    test('given all sides connected, then every corner can hold a pocket', () {
      expect(
        pocketCornersOf(CardinalDirection.values.toSet()),
        CellCorner.values.toSet(),
      );
    });
  });
}
