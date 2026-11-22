import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/app/index.dart';
import 'src/domain/index.dart';
import 'src/file_exchange/index.dart';
import 'src/map/index.dart';
import 'src/menu/index.dart';
import 'src/persistence/index.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final random = Random();
  final textureImages = await loadAreaTextureImages();
  runApp(
    AreaTextureScope(
      images: textureImages,
      child: MurdokuApp(
        menuController: PuzzleMenuController(
          repository: SharedPreferencesPuzzleRepository(
            preferences: SharedPreferencesAsync(),
            codec: const PuzzleJsonCodec(),
          ),
          puzzleFactory: PuzzleFactory(
            nameGenerator: CharacterNameGenerator(random),
            generatePuzzleId: () => generateRandomPuzzleId(random),
          ),
          codec: const PuzzleJsonCodec(),
          fileExchange: const FileSelectorFileExchange(),
          generatePuzzleId: () => generateRandomPuzzleId(random),
        ),
      ),
    ),
  );
}
