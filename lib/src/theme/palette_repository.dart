import 'app_palette.dart';

abstract interface class PaletteRepository {
  Future<AppPalette?> loadPalette();

  Future<void> savePalette(AppPalette palette);
}
