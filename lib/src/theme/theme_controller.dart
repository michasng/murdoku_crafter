import 'package:flutter/foundation.dart';

import 'app_palette.dart';
import 'palette_repository.dart';

/// Holds the palette the app is colored with and remembers the user's choice.
final class ThemeController extends ChangeNotifier {
  /// Creates a controller that remembers the chosen palette in [repository].
  ThemeController({required this.repository});

  /// The palette used until the user chooses one.
  static const defaultPalette = AppPalette.terracottaSand;

  /// Where the chosen palette is stored.
  final PaletteRepository repository;

  AppPalette _palette = defaultPalette;

  /// The palette the app is colored with.
  AppPalette get palette => _palette;

  /// Restores [palette] from the repository, if one was chosen before.
  Future<void> loadPalette() async {
    final storedPalette = await repository.loadPalette();
    if (storedPalette == null) return;
    _palette = storedPalette;
    notifyListeners();
  }

  /// Colors the app with [palette] and remembers the choice.
  Future<void> selectPalette(AppPalette palette) async {
    _palette = palette;
    notifyListeners();
    await repository.savePalette(palette);
  }
}
