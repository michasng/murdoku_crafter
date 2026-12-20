import 'package:material_ui/material_ui.dart';

import 'app_color_scheme.dart';

const _fontFamily = 'Nunito';
const pixelFontFamily = 'Jersey10';
const pixelFontLineHeight = 1.05;
const _cornerRadiusPixels = 20.0;
const _dialogCornerRadiusPixels = 28.0;
const _inputCornerRadiusPixels = 14.0;
const _focusedInputBorderWidthPixels = 2.0;
const _floatingActionButtonElevation = 2.0;
const _appBarTitleFontSizePixels = 22.0;
const _appBarPuzzleTitleFontSizePixels = 30.0;
const appBarPuzzleTitleTextStyle = TextStyle(
  fontFamily: pixelFontFamily,
  fontSize: _appBarPuzzleTitleFontSizePixels,
  fontWeight: FontWeight.normal,
);
const _dividerThicknessPixels = 1.0;
const _dividerIndentPixels = 16.0;
const _selectedTileOpacity = 0.7;
const _errorContainerOpacity = 0.25;
const _outlineOpacity = 0.12;
const _mutedTextOpacity = 0.75;
const _minimumTileHeightPixels = 64.0;
const _buttonPadding = EdgeInsets.symmetric(horizontal: 16);
const _cardMargin = EdgeInsets.symmetric(horizontal: 16, vertical: 6);

ThemeData buildTheme(AppColorScheme colorScheme) {
  final background = colorScheme.background;
  final surface = colorScheme.surface;
  final text = colorScheme.text;
  final secondary = colorScheme.secondary;
  final outline = Color.alphaBlend(
    text.withValues(alpha: _outlineOpacity),
    background,
  );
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
      colorScheme.destructive.withValues(alpha: _errorContainerOpacity),
      surface,
    ),
    onErrorContainer: text,
    surface: surface,
    onSurface: text,
    onSurfaceVariant: Color.alphaBlend(
      text.withValues(alpha: _mutedTextOpacity),
      surface,
    ),
    surfaceContainerLowest: surface,
    surfaceContainerLow: surface,
    surfaceContainer: surface,
    surfaceContainerHigh: background,
    surfaceContainerHighest: outline,
    outlineVariant: outline,
  );
  final roundedShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(_cornerRadiusPixels),
  );
  final inputBorder = UnderlineInputBorder(
    borderRadius: BorderRadius.circular(_inputCornerRadiusPixels),
    borderSide: BorderSide.none,
  );
  return ThemeData(
    colorScheme: materialColorScheme,
    fontFamily: _fontFamily,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: text,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: _fontFamily,
        fontSize: _appBarTitleFontSizePixels,
        fontWeight: FontWeight.w900,
        color: text,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: _cardMargin,
      shape: roundedShape,
      clipBehavior: Clip.antiAlias,
    ),
    listTileTheme: ListTileThemeData(
      shape: roundedShape,
      minTileHeight: _minimumTileHeightPixels,
      selectedColor: text,
      selectedTileColor: Color.alphaBlend(
        secondary.withValues(alpha: _selectedTileOpacity),
        surface,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: outline,
      thickness: _dividerThicknessPixels,
      indent: _dividerIndentPixels,
      endIndent: _dividerIndentPixels,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: background,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: BorderSide(
          color: colorScheme.primary,
          width: _focusedInputBorderWidthPixels,
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_dialogCornerRadiusPixels),
      ),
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
      style: FilledButton.styleFrom(padding: _buttonPadding),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: secondary,
      foregroundColor: text,
      elevation: _floatingActionButtonElevation,
      shape: roundedShape,
    ),
  );
}
