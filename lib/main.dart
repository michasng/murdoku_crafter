import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/app/index.dart';
import 'src/assets/index.dart';
import 'src/domain/index.dart';
import 'src/editor/index.dart';
import 'src/file_exchange/index.dart';
import 'src/map/index.dart';
import 'src/menu/index.dart';
import 'src/persistence/index.dart';
import 'src/play/index.dart';
import 'src/print/index.dart';
import 'src/solver/index.dart';
import 'src/theme/index.dart';
import 'src/visualization/index.dart';

Future<void> main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    // Suppress the browser context menu so long-press placement on mobile web and right-click panning are not interrupted.
    await BrowserContextMenu.disableContextMenu();
  }
  final random = Random();
  final nameSource = await AssetNameSource.load();
  final textures = await listRoomTextures(BundleAssetPathSource());
  final textureFrames = await loadRoomTextureImages(textures);
  final skins = await listSkins(BundleAssetPathSource());
  final skinImages = await loadSkinImages(skins);
  final skinPicker = SkinPicker(random: random, skins: skins);
  final repository = SharedPreferencesPuzzleRepository(
    preferences: SharedPreferencesAsync(),
    codec: const PuzzleJsonCodec(),
  );
  final themeController = ThemeController(
    repository: SharedPreferencesPaletteRepository(
      preferences: SharedPreferencesAsync(),
    ),
  );
  await themeController.loadPalette();
  runApp(
    RoomTextureCatalogScope(
      textures: textures,
      child: SkinCatalogScope(
        skins: skins,
        child: SkinScope(
          images: skinImages,
          child: AnimatedRoomTextureScope(
            frames: textureFrames,
            child: MurdokuApp(
              menuController: PuzzleMenuController(
                repository: repository,
                puzzleFactory: PuzzleFactory(
                  skinPicker: skinPicker,
                  nameGenerator: CharacterNameGenerator(
                    random: random,
                    nameSource: nameSource,
                  ),
                  generatePuzzleId: () => generateRandomPuzzleId(random),
                ),
                codec: const PuzzleJsonCodec(),
                fileExchange: const FileSelectorFileExchange(),
                printer: PrintingPuzzlePrinter(
                  textureFrames: textureFrames,
                  skinImages: skinImages,
                  activeTheme: () => buildTheme(themeController.palette),
                ),
                generatePuzzleId: () => generateRandomPuzzleId(random),
              ),
              createEditorController: (puzzle) => PuzzleEditorController(
                repository: repository,
                nameGenerator: CharacterNameGenerator(
                  random: random,
                  nameSource: nameSource,
                ),
                skinPicker: skinPicker,
                solver: solvePuzzle,
                puzzle: puzzle,
              ),
              createReplayController: (puzzle, result) =>
                  SolverReplayController(puzzle: puzzle, result: result),
              createPlayController: (puzzle) =>
                  PlaySessionController(puzzle: puzzle),
              themeController: themeController,
            ),
          ),
        ),
      ),
    ),
  );
}
