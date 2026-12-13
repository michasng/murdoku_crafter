import 'package:material_ui/material_ui.dart';

import 'puzzle_menu_controller.dart';

const _spinnerSizePixels = 20.0;
const _spinnerStrokeWidthPixels = 2.0;
const _spacingPixels = 8.0;

class PrintSelectedBar extends StatelessWidget {
  const PrintSelectedBar({
    super.key,
    required this.controller,
    required this.onPrintSelected,
  });

  final PuzzleMenuController controller;

  final VoidCallback onPrintSelected;

  @override
  Widget build(BuildContext context) {
    final progress = controller.printProgress;
    return Row(
      mainAxisSize: .min,
      spacing: _spacingPixels,
      children: [
        Tooltip(
          message: 'Alle auswählen',
          child: Checkbox(
            value: controller.allSelected,
            onChanged: controller.hasValidPuzzles
                ? (_) => controller.toggleAllSelected()
                : null,
          ),
        ),
        if (progress != null && progress.pageCount > 0)
          Text('${progress.page} / ${progress.pageCount}'),
        IconButton(
          onPressed: controller.selectedPuzzleIds.isEmpty || controller.printing
              ? null
              : onPrintSelected,
          tooltip: 'Ausgewählte drucken',
          icon: progress == null
              ? const Icon(Icons.local_printshop_rounded)
              : const SizedBox.square(
                  dimension: _spinnerSizePixels,
                  child: CircularProgressIndicator(
                    strokeWidth: _spinnerStrokeWidthPixels,
                  ),
                ),
        ),
      ],
    );
  }
}
