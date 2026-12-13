import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'theme_controller.dart';

const _swatchSizePixels = 24.0;
const _swatchSpacingPixels = 8.0;
const _swatchBorderOpacity = 0.2;

class PalettePickerButton extends StatelessWidget {
  const PalettePickerButton({super.key, required this.controller});

  final ThemeController controller;

  @override
  Widget build(BuildContext context) => PopupMenuButton<AppPalette>(
    tooltip: 'Farbschema wählen',
    icon: const Icon(Icons.palette_outlined),
    initialValue: controller.palette,
    onSelected: controller.selectPalette,
    itemBuilder: (context) => [
      for (final palette in AppPalette.values)
        PopupMenuItem(
          value: palette,
          child: Row(
            spacing: _swatchSpacingPixels,
            children: [
              _Swatch(color: palette.primary),
              _Swatch(color: palette.secondary),
              _Swatch(color: palette.background),
              const Spacer(),
              if (palette == controller.palette) const Icon(Icons.check),
            ],
          ),
        ),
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
