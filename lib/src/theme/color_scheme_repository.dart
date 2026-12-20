import 'app_color_scheme.dart';

abstract interface class ColorSchemeRepository {
  Future<AppColorScheme?> loadColorScheme();

  Future<void> saveColorScheme(AppColorScheme colorScheme);
}
