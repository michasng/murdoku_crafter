import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'palette_swatches.dart';
import 'theme_controller.dart';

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
            children: [
              PaletteSwatches(palette: palette),
              const Spacer(),
              if (palette == controller.palette) const Icon(Icons.check),
            ],
          ),
        ),
    ],
  );
}
