import 'package:material_ui/material_ui.dart';

const _lavender = Color(0xFFB8A9E3);
const _mint = Color(0xFFA8E0C8);
const _peach = Color(0xFFF6C1A6);
const _cream = Color(0xFFFFF9F2);
const _ink = Color(0xFF3D3550);

/// The pastel theme shared by all screens.
ThemeData buildPastelTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: _lavender,
    primaryContainer: _lavender,
    onPrimaryContainer: _ink,
    secondaryContainer: _mint,
    onSecondaryContainer: _ink,
    tertiaryContainer: _peach,
    onTertiaryContainer: _ink,
    surface: _cream,
    onSurface: _ink,
  );
  return ThemeData(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: _cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: _lavender,
      foregroundColor: _ink,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: _mint,
      foregroundColor: _ink,
    ),
  );
}
