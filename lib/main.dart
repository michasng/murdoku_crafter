import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/app/index.dart';
import 'src/domain/index.dart';
import 'src/menu/index.dart';
import 'src/persistence/index.dart';

void main() {
  final random = Random();
  runApp(
    MurdokuApp(
      menuController: PuzzleMenuController(
        repository: SharedPreferencesPuzzleRepository(
          preferences: SharedPreferencesAsync(),
          codec: const PuzzleJsonCodec(),
        ),
        puzzleFactory: PuzzleFactory(
          nameGenerator: CharacterNameGenerator(random),
          generatePuzzleId: () => generateRandomPuzzleId(random),
        ),
      ),
    ),
  );
}
