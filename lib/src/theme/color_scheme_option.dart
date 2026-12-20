import 'package:material_ui/material_ui.dart';

import 'app_color_scheme.dart';
import 'color_scheme_swatches.dart';

const _optionSpacingPixels = 12.0;

class ColorSchemeOption extends StatelessWidget {
  const ColorSchemeOption({super.key, required this.colorScheme});

  static const menuMaxHeightPixels = 360.0;

  final AppColorScheme colorScheme;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: .min,
    spacing: _optionSpacingPixels,
    children: [
      ColorSchemeSwatches(colorScheme: colorScheme),
      Flexible(
        child: Text(colorScheme.displayName, overflow: TextOverflow.ellipsis),
      ),
    ],
  );
}
