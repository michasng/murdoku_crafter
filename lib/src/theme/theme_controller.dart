import 'package:flutter/foundation.dart';

import 'app_color_scheme.dart';
import 'color_scheme_repository.dart';

final class ThemeController extends ChangeNotifier {
  ThemeController({required this.repository});

  static const defaultColorScheme = AppColorScheme.terracottaSand;

  final ColorSchemeRepository repository;

  AppColorScheme _colorScheme = defaultColorScheme;

  AppColorScheme get colorScheme => _colorScheme;

  Future<void> loadColorScheme() async {
    final storedColorScheme = await repository.loadColorScheme();
    if (storedColorScheme == null) return;
    _colorScheme = storedColorScheme;
    notifyListeners();
  }

  Future<void> selectColorScheme(AppColorScheme colorScheme) async {
    _colorScheme = colorScheme;
    notifyListeners();
    await repository.saveColorScheme(colorScheme);
  }
}
