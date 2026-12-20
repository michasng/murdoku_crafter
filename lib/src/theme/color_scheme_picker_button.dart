import 'package:material_ui/material_ui.dart';

import 'app_color_scheme.dart';
import 'color_scheme_option.dart';
import 'theme_controller.dart';

const _checkSpacingPixels = 12.0;

class ColorSchemePickerButton extends StatelessWidget {
  const ColorSchemePickerButton({super.key, required this.controller});

  final ThemeController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => PopupMenuButton<AppColorScheme>(
      tooltip: 'Farbschema wählen',
      icon: const Icon(Icons.palette_outlined),
      initialValue: controller.colorScheme,
      constraints: const BoxConstraints(
        maxHeight: ColorSchemeOption.menuMaxHeightPixels,
      ),
      onSelected: controller.selectColorScheme,
      itemBuilder: (context) => [
        for (final colorScheme in AppColorScheme.values)
          PopupMenuItem(
            value: colorScheme,
            child: Row(
              children: [
                ColorSchemeOption(colorScheme: colorScheme),
                const Spacer(),
                if (colorScheme == controller.colorScheme) ...[
                  const SizedBox(width: _checkSpacingPixels),
                  const Icon(Icons.check),
                ],
              ],
            ),
          ),
      ],
    ),
  );
}
