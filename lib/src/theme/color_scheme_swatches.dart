import 'package:material_ui/material_ui.dart';

import 'app_color_scheme.dart';

const _swatchSizePixels = 24.0;
const _swatchSpacingPixels = 8.0;
const _swatchBorderOpacity = 0.2;

class ColorSchemeSwatches extends StatelessWidget {
  const ColorSchemeSwatches({super.key, required this.colorScheme});

  final AppColorScheme colorScheme;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: .min,
    spacing: _swatchSpacingPixels,
    children: [
      _Swatch(color: colorScheme.primary),
      _Swatch(color: colorScheme.secondary),
      _Swatch(color: colorScheme.background),
    ],
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: _swatchSizePixels,
    height: _swatchSizePixels,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(
        color: Theme.of(
          context,
        ).colorScheme.onSurface.withValues(alpha: _swatchBorderOpacity),
      ),
    ),
  );
}
