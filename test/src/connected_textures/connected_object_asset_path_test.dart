import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_maker/src/connected_textures/index.dart';
import 'package:murdoku_maker/src/domain/index.dart';

/// Every valid variant of a connected object type with the eight-bit mask
/// naming it: the connected sides in north, east, south, west bit order,
/// then the pocket corners in north-east, south-east, south-west,
/// north-west bit order.
const masksByVariants =
    <({Set<CardinalDirection> sides, Set<CellCorner> corners, String mask})>[
      (sides: {}, corners: {}, mask: '00000000'),
      (sides: {CardinalDirection.north}, corners: {}, mask: '10000000'),
      (sides: {CardinalDirection.east}, corners: {}, mask: '01000000'),
      (
        sides: {CardinalDirection.north, CardinalDirection.east},
        corners: {},
        mask: '11000000',
      ),
      (
        sides: {CardinalDirection.north, CardinalDirection.east},
        corners: {CellCorner.northEast},
        mask: '11001000',
      ),
      (sides: {CardinalDirection.south}, corners: {}, mask: '00100000'),
      (
        sides: {CardinalDirection.north, CardinalDirection.south},
        corners: {},
        mask: '10100000',
      ),
      (
        sides: {CardinalDirection.east, CardinalDirection.south},
        corners: {},
        mask: '01100000',
      ),
      (
        sides: {CardinalDirection.east, CardinalDirection.south},
        corners: {CellCorner.southEast},
        mask: '01100100',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
        },
        corners: {},
        mask: '11100000',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
        },
        corners: {CellCorner.northEast},
        mask: '11101000',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
        },
        corners: {CellCorner.southEast},
        mask: '11100100',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
        },
        corners: {CellCorner.northEast, CellCorner.southEast},
        mask: '11101100',
      ),
      (sides: {CardinalDirection.west}, corners: {}, mask: '00010000'),
      (
        sides: {CardinalDirection.north, CardinalDirection.west},
        corners: {},
        mask: '10010000',
      ),
      (
        sides: {CardinalDirection.north, CardinalDirection.west},
        corners: {CellCorner.northWest},
        mask: '10010001',
      ),
      (
        sides: {CardinalDirection.east, CardinalDirection.west},
        corners: {},
        mask: '01010000',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.west,
        },
        corners: {},
        mask: '11010000',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.west,
        },
        corners: {CellCorner.northEast},
        mask: '11011000',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.west,
        },
        corners: {CellCorner.northWest},
        mask: '11010001',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.west,
        },
        corners: {CellCorner.northEast, CellCorner.northWest},
        mask: '11011001',
      ),
      (
        sides: {CardinalDirection.south, CardinalDirection.west},
        corners: {},
        mask: '00110000',
      ),
      (
        sides: {CardinalDirection.south, CardinalDirection.west},
        corners: {CellCorner.southWest},
        mask: '00110010',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {},
        mask: '10110000',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.southWest},
        mask: '10110010',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.northWest},
        mask: '10110001',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.southWest, CellCorner.northWest},
        mask: '10110011',
      ),
      (
        sides: {
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {},
        mask: '01110000',
      ),
      (
        sides: {
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.southEast},
        mask: '01110100',
      ),
      (
        sides: {
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.southWest},
        mask: '01110010',
      ),
      (
        sides: {
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.southEast, CellCorner.southWest},
        mask: '01110110',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {},
        mask: '11110000',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.northEast},
        mask: '11111000',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.southEast},
        mask: '11110100',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.southWest},
        mask: '11110010',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.northWest},
        mask: '11110001',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.northEast, CellCorner.southEast},
        mask: '11111100',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.northEast, CellCorner.southWest},
        mask: '11111010',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.northEast, CellCorner.northWest},
        mask: '11111001',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.southEast, CellCorner.southWest},
        mask: '11110110',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.southEast, CellCorner.northWest},
        mask: '11110101',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {CellCorner.southWest, CellCorner.northWest},
        mask: '11110011',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {
          CellCorner.northEast,
          CellCorner.southEast,
          CellCorner.southWest,
        },
        mask: '11111110',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {
          CellCorner.northEast,
          CellCorner.southEast,
          CellCorner.northWest,
        },
        mask: '11111101',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {
          CellCorner.northEast,
          CellCorner.southWest,
          CellCorner.northWest,
        },
        mask: '11111011',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {
          CellCorner.southEast,
          CellCorner.southWest,
          CellCorner.northWest,
        },
        mask: '11110111',
      ),
      (
        sides: {
          CardinalDirection.north,
          CardinalDirection.east,
          CardinalDirection.south,
          CardinalDirection.west,
        },
        corners: {
          CellCorner.northEast,
          CellCorner.southEast,
          CellCorner.southWest,
          CellCorner.northWest,
        },
        mask: '11111111',
      ),
    ];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('connectedObjectAssetPath', () {
    for (final objectType in ObjectType.values.where(
      (type) => type.hasConnectedTextures,
    )) {
      test('given any valid variant of ${objectType.name}s, then each '
          'variant maps to its own path, named by an eight-bit mask of '
          'the connected sides and pocket corners', () {
        final assetPaths = [
          for (final (:sides, :corners, mask: _) in masksByVariants)
            connectedObjectAssetPath(objectType, sides, corners),
        ];

        expect(assetPaths, hasLength(connectedTextureVariantCount));
        expect(assetPaths.toSet(), hasLength(connectedTextureVariantCount));
        expect(assetPaths, [
          for (final (sides: _, corners: _, :mask) in masksByVariants)
            'assets/objects/${objectType.name}/$mask.svg',
        ]);
      });

      test('given any valid variant of ${objectType.name}s, then the '
          'mapped variant file is bundled', () async {
        for (final (:sides, :corners, mask: _) in masksByVariants) {
          final assetPath = connectedObjectAssetPath(
            objectType,
            sides,
            corners,
          );

          await rootBundle.load(assetPath);
        }
      });
    }
  });
}
