import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/connected_textures/index.dart';
import 'package:murdoku_maker/src/domain/index.dart';

/// The two sides flanking [corner].
Set<CardinalDirection> _flanksOf(CellCorner corner) => switch (corner) {
  CellCorner.northEast => {CardinalDirection.north, CardinalDirection.east},
  CellCorner.southEast => {CardinalDirection.east, CardinalDirection.south},
  CellCorner.southWest => {CardinalDirection.south, CardinalDirection.west},
  CellCorner.northWest => {CardinalDirection.west, CardinalDirection.north},
};

void main() {
  group('variantCombinations', () {
    test('given the valid variants, then there is one distinct variant per '
        'combination of sides and pocket corners', () {
      expect(variantCombinations, hasLength(connectedTextureVariantCount));
      expect(
        variantCombinations.toSet(),
        hasLength(connectedTextureVariantCount),
      );
    });

    test('given any variant, then each of its pocket corners is flanked by '
        'two connected sides', () {
      for (final (:sides, :corners) in variantCombinations) {
        for (final corner in corners) {
          expect(sides, containsAll(_flanksOf(corner)));
        }
      }
    });
  });
}
