import 'package:material_ui/material_ui.dart';

import 'app_color_scheme.dart';
import 'color_scheme_swatches.dart';

class ColorSchemeOption extends StatelessWidget {
  const ColorSchemeOption({super.key, required this.colorScheme});

  static const menuMaxHeightPixels = 360.0;

  final AppColorScheme colorScheme;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: .min,
    spacing: 12,
    children: [
      ColorSchemeSwatches(colorScheme: colorScheme),
      Flexible(
        child: Text(colorScheme.displayName, overflow: TextOverflow.ellipsis),
      ),
    ],
  );
}
