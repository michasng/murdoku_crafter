import '../theme/app_color_scheme.dart';

final class PuzzleSettings {
  const PuzzleSettings({
    required this.name,
    required this.description,
    required this.colorScheme,
  });

  final String name;

  final String description;

  final AppColorScheme? colorScheme;
}
