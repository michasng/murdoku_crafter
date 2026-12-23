import 'package:material_ui/material_ui.dart';

import 'app_color_scheme.dart';

const pixelFontFamily = 'Jersey10';
const pixelFontLineHeight = 1.05;
const appBarPuzzleTitleTextStyle = TextStyle(
  fontFamily: pixelFontFamily,
  fontSize: 30,
  fontWeight: FontWeight.normal,
);

ThemeData buildTheme(AppColorScheme colorScheme) {
  const fontFamily = 'Nunito';
  const dividerIndentPixels = 16.0;
  final background = colorScheme.background;
  final surface = colorScheme.surface;
  final text = colorScheme.text;
  final secondary = colorScheme.secondary;
  final outline = Color.alphaBlend(text.withValues(alpha: 0.12), background);
  final materialColorScheme = ColorScheme.fromSeed(
    seedColor: colorScheme.primary,
    primary: colorScheme.primary,
    onPrimary: surface,
    primaryContainer: secondary,
    onPrimaryContainer: text,
    secondary: colorScheme.primary,
    onSecondary: surface,
    secondaryContainer: secondary,
    onSecondaryContainer: text,
    tertiaryContainer: secondary,
    onTertiaryContainer: text,
    error: colorScheme.destructive,
    onError: surface,
    errorContainer: Color.alphaBlend(
      colorScheme.destructive.withValues(alpha: 0.25),
      surface,
    ),
    onErrorContainer: text,
    surface: surface,
    onSurface: text,
    onSurfaceVariant: Color.alphaBlend(text.withValues(alpha: 0.75), surface),
    surfaceContainerLowest: surface,
    surfaceContainerLow: surface,
    surfaceContainer: surface,
    surfaceContainerHigh: background,
    surfaceContainerHighest: outline,
    outlineVariant: outline,
  );
  final roundedShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(20),
  );
  final inputBorder = UnderlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide.none,
  );
  return ThemeData(
    colorScheme: materialColorScheme,
    fontFamily: fontFamily,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: text,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: fontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w900,
        color: text,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: roundedShape,
      clipBehavior: Clip.antiAlias,
    ),
    listTileTheme: ListTileThemeData(
      shape: roundedShape,
      minTileHeight: 64,
      selectedColor: text,
      selectedTileColor: Color.alphaBlend(
        secondary.withValues(alpha: 0.7),
        surface,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: outline,
      thickness: 1,
      indent: dividerIndentPixels,
      endIndent: dividerIndentPixels,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: background,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      shape: roundedShape,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: text,
      shape: roundedShape,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: secondary,
      foregroundColor: text,
      elevation: 2,
      shape: roundedShape,
    ),
  );
}
