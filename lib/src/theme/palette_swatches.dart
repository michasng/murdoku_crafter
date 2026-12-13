import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';

const _swatchSizePixels = 24.0;
const _swatchSpacingPixels = 8.0;
const _swatchBorderOpacity = 0.2;

class PaletteSwatches extends StatelessWidget {
  const PaletteSwatches({super.key, required this.palette});

  final AppPalette palette;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: .min,
    spacing: _swatchSpacingPixels,
    children: [
      _Swatch(color: palette.primary),
      _Swatch(color: palette.secondary),
      _Swatch(color: palette.background),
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
        color: Theme.of(context).colorScheme.onSurface
            .withValues(alpha: _swatchBorderOpacity),
      ),
    ),
  );
}
