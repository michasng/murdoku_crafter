import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/internal/multi_cell_object_asset_paths.dart';
import 'package:murdoku_crafter/src/internal/object_asset_path.dart';
import 'package:murdoku_crafter/src/internal/window_asset_path.dart';
import 'package:murdoku_crafter/src/print/index.dart';
import 'package:murdoku_crafter/src/theme/index.dart';

import '../assets/create_png_bytes.dart';
import '../assets/encode_asset_manifest.dart';
import '../assets/memory_asset_bundle_fake.dart';
import '../create_test_puzzle.dart';

Set<String> _allObjectAssetPaths() => {
  for (final objectType in ObjectType.values) ...[
    for (final variant in objectType.variants)
      if (variant.isMultiCell)
        ...multiCellObjectAssetPaths(objectType, variant)
      else
        objectAssetPath(variant),
  ],
  for (final orientation in CellEdgeOrientation.values)
    windowAssetPath(orientation),
};

void main() {
  group('PrintingPuzzlePrinter', () {
    setUp(() {
      PaintingBinding.instance.imageCache.clear();
    });

    group('given a custom asset bundle', () {
      testWidgets(
        'preloads and renders object images from the injected bundle',
        (tester) async {
          final flowerAssetPath = objectAssetPath(
            ObjectType.flower.defaultVariant,
          );
          final basePuzzle = createTestPuzzle(id: '1', name: 'Testrätsel');
          final cells = List<Cell>.of(basePuzzle.cells);
          cells[0] = cells[0].copyWith(objectType: () => ObjectType.flower);
          final puzzle = basePuzzle.copyWith(cells: cells);

          String? presentedName;
          Uint8List? presentedBytes;

          final requestedKeys = await tester.runAsync(() async {
            final pngBytes = await createPngBytes(2, 2);
            final assetPaths = _allObjectAssetPaths();
            final bundle = MemoryAssetBundleFake({
              'AssetManifest.bin': encodeAssetManifest(assetPaths),
              for (final path in assetPaths) path: pngBytes,
            });
            final printer = PrintingPuzzlePrinter(
              textureFrames: const {},
              skinImages: const {},
              activeTheme: () => buildTheme(AppColorScheme.sageOat),
              assetBundle: bundle,
              presentPdf: (bytes, name) async {
                presentedBytes = bytes;
                presentedName = name;
              },
            );

            await printer.printPuzzles([puzzle], onProgress: (_) {});
            return bundle.requestedKeys;
          });

          expect(requestedKeys, contains(flowerAssetPath));
          expect(
            PaintingBinding.instance.imageCache.containsKey(
              AssetBundleImageKey(
                bundle: rootBundle,
                name: flowerAssetPath,
                scale: 1.0,
              ),
            ),
            isFalse,
          );
          expect(presentedName, 'Murdoku');
          expect(presentedBytes, isNotEmpty);
        },
      );
    });

    group('given custom print pages', () {
      testWidgets(
        'renders the pages with the given document name and reports progress',
        (tester) async {
          String? presentedName;
          Uint8List? presentedBytes;
          final progress = <PrintProgress>[];

          await tester.runAsync(() async {
            final pngBytes = await createPngBytes(2, 2);
            final assetPaths = _allObjectAssetPaths();
            final bundle = MemoryAssetBundleFake({
              'AssetManifest.bin': encodeAssetManifest(assetPaths),
              for (final path in assetPaths) path: pngBytes,
            });
            final printer = PrintingPuzzlePrinter(
              textureFrames: const {},
              skinImages: const {},
              activeTheme: () => buildTheme(AppColorScheme.sageOat),
              assetBundle: bundle,
              presentPdf: (bytes, name) async {
                presentedBytes = bytes;
                presentedName = name;
              },
            );
            final pages = <PrintPage>[
              (
                sheet: const SizedBox(
                  width: PuzzleSheet.widthPoints,
                  height: PuzzleSheet.heightPoints,
                  child: ColoredBox(color: Colors.white),
                ),
                colorScheme: null,
                adjustableMargins: true,
              ),
              (
                sheet: const SizedBox(
                  width: PuzzleSheet.widthPoints,
                  height: PuzzleSheet.heightPoints,
                  child: ColoredBox(color: Colors.white),
                ),
                colorScheme: null,
                adjustableMargins: true,
              ),
            ];

            await printer.printPages(
              pages,
              documentName: 'Hilfe',
              onProgress: progress.add,
            );
          });

          expect(presentedName, 'Hilfe');
          expect(presentedBytes, isNotEmpty);
          expect(progress, [
            (page: 0, pageCount: 2),
            (page: 1, pageCount: 2),
            (page: 2, pageCount: 2),
          ]);
        },
      );
    });
  });
}
