import '../theme/app_palette.dart';

final class PuzzleSettings {
  const PuzzleSettings({
    required this.name,
    required this.description,
    required this.palette,
  });

  final String name;

  final String description;

  final AppPalette? palette;
}
