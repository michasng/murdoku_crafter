import 'package:material_ui/material_ui.dart';

enum AppPalette {
  terracottaSand(
    background: Color(0xFFF3E8D6),
    surface: Color(0xFFFFFAF2),
    text: Color(0xFF4A3B36),
    primary: Color(0xFFB85C3C),
    secondary: Color(0xFFF3CDB5),
    destructive: Color(0xFFA93F45),
  ),

  sageOat(
    background: Color(0xFFEEEADF),
    surface: Color(0xFFFBFAF5),
    text: Color(0xFF38413A),
    primary: Color(0xFF5B7C60),
    secondary: Color(0xFFD3E2CB),
    destructive: Color(0xFFB04F47),
  ),

  dustyRoseCream(
    background: Color(0xFFF5ECE6),
    surface: Color(0xFFFFFAF7),
    text: Color(0xFF4B3A3D),
    primary: Color(0xFFA85C70),
    secondary: Color(0xFFF0D2D9),
    destructive: Color(0xFFA3403B),
  ),

  tealButter(
    background: Color(0xFFF4EEDB),
    surface: Color(0xFFFFFCF3),
    text: Color(0xFF3B4540),
    primary: Color(0xFF3D7F6D),
    secondary: Color(0xFFF5E2A3),
    destructive: Color(0xFFB0454B),
  ),

  slateBlueLinen(
    background: Color(0xFFF0ECE4),
    surface: Color(0xFFFCFBF8),
    text: Color(0xFF2F3B44),
    primary: Color(0xFF4C7391),
    secondary: Color(0xFFD3E2EC),
    destructive: Color(0xFFB0504A),
  ),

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

  final Color background;

  final Color surface;

  final Color text;

  final Color primary;

  final Color secondary;

  final Color destructive;
}
