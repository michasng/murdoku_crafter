import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

const _badgeFontSizeFraction = 0.7;

/// The initial of [character] on a circle of [sizePixels].
class CharacterBadge extends StatelessWidget {
  /// Creates the badge of [character].
  const CharacterBadge({
    super.key,
    required this.character,
    required this.sizePixels,
  });

  /// The character whose initial is shown.
  final Character character;

  /// The width and height of the badge.
  final double sizePixels;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: sizePixels,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          shape: BoxShape.circle,
          border: Border.all(color: colorScheme.onSurface),
        ),
        child: Center(
          child: Text(
            character.initial,
            style: TextStyle(
              fontSize: sizePixels * _badgeFontSizeFraction,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
