import 'package:shared_preferences/shared_preferences.dart';

import 'app_color_scheme.dart';
import 'color_scheme_repository.dart';

final class SharedPreferencesColorSchemeRepository
    implements ColorSchemeRepository {
  const SharedPreferencesColorSchemeRepository({required this.preferences});

  // Kept as "palette" for backwards compatibility with stored preferences.
  static const _key = 'settings.palette';

  final SharedPreferencesAsync preferences;

  @override
  Future<AppColorScheme?> loadColorScheme() async {
    final name = await preferences.getString(_key);
    return AppColorScheme.values.asNameMap()[name];
  }

  @override
  Future<void> saveColorScheme(AppColorScheme colorScheme) =>
      preferences.setString(_key, colorScheme.name);
}
