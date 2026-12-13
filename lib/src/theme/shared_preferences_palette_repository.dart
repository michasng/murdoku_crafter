import 'package:shared_preferences/shared_preferences.dart';

import 'app_palette.dart';
import 'palette_repository.dart';

final class SharedPreferencesPaletteRepository implements PaletteRepository {
  const SharedPreferencesPaletteRepository({required this.preferences});

  static const _key = 'settings.palette';

  final SharedPreferencesAsync preferences;

  @override
  Future<AppPalette?> loadPalette() async {
    final name = await preferences.getString(_key);
    return AppPalette.values.asNameMap()[name];
  }

  @override
  Future<void> savePalette(AppPalette palette) =>
      preferences.setString(_key, palette.name);
}
