import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

class CharacterBadge extends StatelessWidget {
  const CharacterBadge({
    super.key,
    required this.character,
    required this.sizePixels,
  });

  final Character character;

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
              fontSize: sizePixels * 0.7,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
