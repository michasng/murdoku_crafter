import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/connected_textures/index.dart';
import 'package:murdoku_maker/src/domain/index.dart';

/// Every combination of connected sides with the four-bit mask naming its
/// variant, in north, east, south, west bit order.
const _masksBySides = <({Set<CardinalDirection> sides, String mask})>[
  (sides: {}, mask: '0000'),
  (sides: {CardinalDirection.north}, mask: '1000'),
  (sides: {CardinalDirection.east}, mask: '0100'),
  (sides: {CardinalDirection.north, CardinalDirection.east}, mask: '1100'),
  (sides: {CardinalDirection.south}, mask: '0010'),
  (sides: {CardinalDirection.north, CardinalDirection.south}, mask: '1010'),
  (sides: {CardinalDirection.east, CardinalDirection.south}, mask: '0110'),
  (
    sides: {
      CardinalDirection.north,
      CardinalDirection.east,
      CardinalDirection.south,
    },
    mask: '1110',
  ),
  (sides: {CardinalDirection.west}, mask: '0001'),
  (sides: {CardinalDirection.north, CardinalDirection.west}, mask: '1001'),
  (sides: {CardinalDirection.east, CardinalDirection.west}, mask: '0101'),
  (
    sides: {
      CardinalDirection.north,
      CardinalDirection.east,
      CardinalDirection.west,
    },
    mask: '1101',
  ),
  (sides: {CardinalDirection.south, CardinalDirection.west}, mask: '0011'),
  (
    sides: {
      CardinalDirection.north,
      CardinalDirection.south,
      CardinalDirection.west,
    },
    mask: '1011',
  ),
  (
    sides: {
      CardinalDirection.east,
      CardinalDirection.south,
      CardinalDirection.west,
    },
    mask: '0111',
  ),
  (
    sides: {
      CardinalDirection.north,
      CardinalDirection.east,
      CardinalDirection.south,
      CardinalDirection.west,
    },
    mask: '1111',
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('connectedObjectAssetPath', () {
    for (final objectType in ObjectType.values.where(
      (type) => type.hasConnectedTextures,
    )) {
      test('given any combination of connected sides of ${objectType.name}s, '
          'then each combination maps to its own variant path, named by a '
          'four-bit mask in north, east, south, west bit order', () {
        final assetPaths = [
          for (final (:sides, mask: _) in _masksBySides)
            connectedObjectAssetPath(objectType, sides),
        ];

        expect(assetPaths, [
          for (final (sides: _, :mask) in _masksBySides)
            'assets/objects/${objectType.name}/$mask.svg',
        ]);
      });

      test('given any combination of connected sides of ${objectType.name}s, '
          'then the mapped variant file is bundled', () async {
        for (final (:sides, mask: _) in _masksBySides) {
          final assetPath = connectedObjectAssetPath(objectType, sides);

          await rootBundle.load(assetPath);
        }
      });
    }
  });
}
