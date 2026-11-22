import 'package:material_ui/material_ui.dart';

/// A color palette the app can be themed with; every color on screen is one
/// of its six roles or derived from them.
enum AppPalette {
  /// Clay-colored primary on warm sand.
  terracottaSand(
    background: Color(0xFFF3E8D6),
    surface: Color(0xFFFFFAF2),
    text: Color(0xFF4A3B36),
    primary: Color(0xFFB85C3C),
    secondary: Color(0xFFF3CDB5),
    destructive: Color(0xFFA93F45),
  ),

  /// Muted green on oat.
  sageOat(
    background: Color(0xFFEEEADF),
    surface: Color(0xFFFBFAF5),
    text: Color(0xFF38413A),
    primary: Color(0xFF5B7C60),
    secondary: Color(0xFFD3E2CB),
    destructive: Color(0xFFB04F47),
  ),

  /// Muted rose on cream.
  dustyRoseCream(
    background: Color(0xFFF5ECE6),
    surface: Color(0xFFFFFAF7),
    text: Color(0xFF4B3A3D),
    primary: Color(0xFFA85C70),
    secondary: Color(0xFFF0D2D9),
    destructive: Color(0xFFA3403B),
  ),

  /// Deep teal with butter.
  tealButter(
    background: Color(0xFFF4EEDB),
    surface: Color(0xFFFFFCF3),
    text: Color(0xFF3B4540),
    primary: Color(0xFF3D7F6D),
    secondary: Color(0xFFF5E2A3),
    destructive: Color(0xFFB0454B),
  ),

  /// Dusty blue on linen.
  slateBlueLinen(
    background: Color(0xFFF0ECE4),
    surface: Color(0xFFFCFBF8),
    text: Color(0xFF2F3B44),
    primary: Color(0xFF4C7391),
    secondary: Color(0xFFD3E2EC),
    destructive: Color(0xFFB0504A),
  ),

  /// Honey with cocoa.
  honeyCocoa(
    background: Color(0xFFF6EBD9),
    surface: Color(0xFFFFFBF3),
    text: Color(0xFF4A3B36),
    primary: Color(0xFF9C6224),
    secondary: Color(0xFFF6DB98),
    destructive: Color(0xFFA93F45),
  );

  const AppPalette({
    required this.background,
    required this.surface,
    required this.text,
    required this.primary,
    required this.secondary,
    required this.destructive,
  });

  /// Behind everything: screens, app bar and input fields.
  final Color background;

  /// Cards, panels and dialogs; text on primary buttons.
  final Color surface;

  /// All text, icons and map lines.
  final Color text;

  /// The main action of each screen, text buttons and focus.
  final Color primary;

  /// Secondary actions, selected rows and the "unchecked" badge.
  final Color secondary;

  /// Deleting and the "invalid" badge.
  final Color destructive;
}
