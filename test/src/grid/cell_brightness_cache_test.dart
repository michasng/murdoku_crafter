import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/internal/object_asset_path.dart';
import 'package:murdoku_crafter/src/internal/object_part_asset_path.dart';

RgbaPixels _solidPixels(
  int red,
  int green,
  int blue, {
  int alpha = 255,
  int size = 2,
}) {
  final bytes = Uint8List(size * size * 4);
  for (var offset = 0; offset < bytes.length; offset += 4) {
    bytes[offset] = red;
    bytes[offset + 1] = green;
    bytes[offset + 2] = blue;
    bytes[offset + 3] = alpha;
  }
  return RgbaPixels(width: size, height: size, bytes: bytes);
}

void main() {
  group('CellBrightnessCache', () {
    group('given cells without an object', () {
      const snow = AreaTexture('schnee');
      const obsidian = AreaTexture('obsidian');

      test(
        'returns light for a bright area texture and dark for a dark one',
        () {
          final cache = CellBrightnessCache(
            areaTexturePixels: {
              snow: _solidPixels(245, 250, 250),
              obsidian: _solidPixels(20, 18, 29),
            },
            objectPixelsByAssetPath: const {},
          );

          expect(
            cache.resolveBrightness(areaTexture: snow),
            ui.Brightness.light,
          );
          expect(
            cache.resolveBrightness(areaTexture: obsidian),
            ui.Brightness.dark,
          );
        },
      );

      test('falls back to the default area texture when missing and returns '
          'null when neither is present', () {
        const missing = AreaTexture('unknown');
        final withDefault = CellBrightnessCache(
          areaTexturePixels: {
            AreaTexture.defaultTexture: _solidPixels(20, 18, 29),
          },
          objectPixelsByAssetPath: const {},
        );
        final empty = CellBrightnessCache.empty();

        expect(
          withDefault.resolveBrightness(areaTexture: missing),
          ui.Brightness.dark,
        );
        expect(empty.resolveBrightness(areaTexture: missing), isNull);
      });

      test('caches area texture brightness without recomputing', () {
        final areaPixels = <AreaTexture, RgbaPixels>{
          snow: _solidPixels(245, 250, 250),
        };
        final cache = CellBrightnessCache(
          areaTexturePixels: areaPixels,
          objectPixelsByAssetPath: const {},
        );

        expect(cache.resolveBrightness(areaTexture: snow), ui.Brightness.light);

        areaPixels[snow] = _solidPixels(10, 10, 10);

        expect(cache.resolveBrightness(areaTexture: snow), ui.Brightness.light);
      });
    });

    group('given cells with a single-cell object', () {
      const snow = AreaTexture('schnee');
      const obsidian = AreaTexture('obsidian');

      test('composites opaque object pixels over the area texture', () {
        final cache = CellBrightnessCache(
          areaTexturePixels: {
            snow: _solidPixels(245, 250, 250),
            obsidian: _solidPixels(20, 18, 29),
          },
          objectPixelsByAssetPath: {
            objectAssetPath(ObjectType.glowstone.defaultVariant): _solidPixels(
              240,
              220,
              150,
            ),
            objectAssetPath(ObjectType.enderChest.defaultVariant): _solidPixels(
              20,
              30,
              35,
            ),
          },
        );

        expect(
          cache.resolveBrightness(
            areaTexture: obsidian,
            objectType: ObjectType.glowstone,
          ),
          ui.Brightness.light,
        );
        expect(
          cache.resolveBrightness(
            areaTexture: snow,
            objectType: ObjectType.enderChest,
          ),
          ui.Brightness.dark,
        );
      });

      test('lets area texture show through transparent object pixels', () {
        final bytes = Uint8List(4 * 4 * 4);
        bytes[0] = 255;
        bytes[1] = 255;
        bytes[2] = 0;
        bytes[3] = 255;
        final mostlyTransparent = RgbaPixels(width: 4, height: 4, bytes: bytes);
        final cache = CellBrightnessCache(
          areaTexturePixels: {
            snow: _solidPixels(245, 250, 250),
            obsidian: _solidPixels(20, 18, 29),
          },
          objectPixelsByAssetPath: {
            objectAssetPath(ObjectType.flower.defaultVariant):
                mostlyTransparent,
          },
        );

        expect(
          cache.resolveBrightness(
            areaTexture: obsidian,
            objectType: ObjectType.flower,
          ),
          ui.Brightness.dark,
        );
        expect(
          cache.resolveBrightness(
            areaTexture: snow,
            objectType: ObjectType.flower,
          ),
          ui.Brightness.light,
        );
      });

      test('caches brightness per object variant independently', () {
        final lightOre = ObjectType.ore.defaultVariant;
        final darkOre = ObjectType.ore.variants.firstWhere(
          (variant) => variant.id == 'deepslate_coal_ore',
        );
        final cache = CellBrightnessCache(
          areaTexturePixels: {obsidian: _solidPixels(20, 18, 29)},
          objectPixelsByAssetPath: {
            objectAssetPath(lightOre): _solidPixels(220, 220, 220),
            objectAssetPath(darkOre): _solidPixels(40, 40, 45),
          },
        );

        expect(
          cache.resolveBrightness(
            areaTexture: obsidian,
            objectType: ObjectType.ore,
            objectVariant: lightOre,
          ),
          ui.Brightness.light,
        );
        expect(
          cache.resolveBrightness(
            areaTexture: obsidian,
            objectType: ObjectType.ore,
            objectVariant: darkOre,
          ),
          ui.Brightness.dark,
        );
      });

      test('composites object and area textures of different sizes', () {
        final cache = CellBrightnessCache(
          areaTexturePixels: {obsidian: _solidPixels(20, 18, 29, size: 2)},
          objectPixelsByAssetPath: {
            objectAssetPath(ObjectType.glowstone.defaultVariant): _solidPixels(
              240,
              220,
              150,
              size: 4,
            ),
          },
        );

        expect(
          cache.resolveBrightness(
            areaTexture: obsidian,
            objectType: ObjectType.glowstone,
          ),
          ui.Brightness.light,
        );
      });
    });

    group('given cells with a multi-cell object', () {
      const obsidian = AreaTexture('obsidian');

      test('caches brightness per part index for a multi-cell object', () {
        final largeChest = ObjectType.chest.variants.firstWhere(
          (variant) => variant.id == 'large_chest',
        );
        final cache = CellBrightnessCache(
          areaTexturePixels: {obsidian: _solidPixels(20, 18, 29)},
          objectPixelsByAssetPath: {
            objectPartAssetPath(
              ObjectType.chest,
              largeChest,
              ObjectType.defaultOrientation,
              0,
            ): _solidPixels(
              230,
              220,
              200,
            ),
            objectPartAssetPath(
              ObjectType.chest,
              largeChest,
              ObjectType.defaultOrientation,
              1,
            ): _solidPixels(
              30,
              25,
              20,
            ),
          },
        );

        expect(
          cache.resolveBrightness(
            areaTexture: obsidian,
            objectType: ObjectType.chest,
            objectVariant: largeChest,
            objectPartIndex: 0,
          ),
          ui.Brightness.light,
        );
        expect(
          cache.resolveBrightness(
            areaTexture: obsidian,
            objectType: ObjectType.chest,
            objectVariant: largeChest,
            objectPartIndex: 1,
          ),
          ui.Brightness.dark,
        );
      });

      test('composites rotatable multi-cell object parts', () {
        final bedVariant = ObjectType.bed.defaultVariant;
        final objectPixels = <String, RgbaPixels>{
          objectPartAssetPath(
            ObjectType.bed,
            bedVariant,
            CardinalDirection.west,
            0,
          ): _solidPixels(
            240,
            240,
            240,
          ),
          objectPartAssetPath(
            ObjectType.bed,
            bedVariant,
            CardinalDirection.west,
            1,
          ): _solidPixels(
            30,
            20,
            20,
          ),
        };
        final cache = CellBrightnessCache(
          areaTexturePixels: {obsidian: _solidPixels(20, 18, 29)},
          objectPixelsByAssetPath: objectPixels,
        );

        expect(
          cache.resolveBrightness(
            areaTexture: obsidian,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.west,
            objectPartIndex: 0,
          ),
          ui.Brightness.light,
        );
        expect(
          cache.resolveBrightness(
            areaTexture: obsidian,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.west,
            objectPartIndex: 1,
          ),
          ui.Brightness.dark,
        );

        objectPixels[objectPartAssetPath(
          ObjectType.bed,
          bedVariant,
          CardinalDirection.west,
          0,
        )] = _solidPixels(
          10,
          10,
          10,
        );

        expect(
          cache.resolveBrightness(
            areaTexture: obsidian,
            objectType: ObjectType.bed,
            objectOrientation: CardinalDirection.west,
            objectPartIndex: 0,
          ),
          ui.Brightness.light,
        );
      });
    });
  });
}
