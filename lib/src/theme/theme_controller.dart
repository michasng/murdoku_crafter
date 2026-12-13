import 'package:flutter/foundation.dart';

import 'app_palette.dart';
import 'palette_repository.dart';

final class ThemeController extends ChangeNotifier {
  ThemeController({required this.repository});

  static const defaultPalette = AppPalette.terracottaSand;

  final PaletteRepository repository;

  AppPalette _palette = defaultPalette;

  AppPalette get palette => _palette;

  Future<void> loadPalette() async {
    final storedPalette = await repository.loadPalette();
    if (storedPalette == null) return;
    _palette = storedPalette;
    notifyListeners();
  }

  Future<void> selectPalette(AppPalette palette) async {
    _palette = palette;
    notifyListeners();
    await repository.savePalette(palette);
  }
}
