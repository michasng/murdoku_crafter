import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

class PersonBadge extends StatelessWidget {
  const PersonBadge({
    super.key,
    required this.person,
    required this.sizePixels,
  });

  final Person person;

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
            person.initial,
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
