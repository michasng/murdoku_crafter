import 'package:shared_preferences/shared_preferences.dart';

import 'app_palette.dart';
import 'palette_repository.dart';

/// A [PaletteRepository] storing the palette's name in shared preferences.
final class SharedPreferencesPaletteRepository implements PaletteRepository {
  /// Creates a repository on [preferences].
  const SharedPreferencesPaletteRepository({required this.preferences});

  static const _key = 'settings.palette';

  /// The underlying key-value storage.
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
