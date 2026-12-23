import 'package:material_ui/material_ui.dart';

import 'puzzle_menu_controller.dart';

class SelectionActionBar extends StatelessWidget {
  const SelectionActionBar({
    super.key,
    required this.controller,
    required this.onPrintSelected,
    required this.onCopySelected,
    required this.onMoveSelected,
  });

  final PuzzleMenuController controller;

  final VoidCallback onPrintSelected;

  final VoidCallback onCopySelected;

  final VoidCallback onMoveSelected;

  @override
  Widget build(BuildContext context) {
    final progress = controller.printProgress;
    final selected = controller.selectedPuzzleIds.isNotEmpty;
    return Row(
      mainAxisSize: .min,
      spacing: 8,
      children: [
        Tooltip(
          message: 'Alle auswählen',
          child: Checkbox(
            value: controller.allSelected,
            onChanged: controller.visiblePuzzles.isNotEmpty
                ? (_) => controller.toggleAllSelected()
                : null,
          ),
        ),
        if (progress != null && progress.pageCount > 0)
          Text('${progress.page} / ${progress.pageCount}'),
        IconButton(
          onPressed: controller.printable && !controller.printing
              ? onPrintSelected
              : null,
          tooltip: 'Ausgewählte drucken',
          icon: progress == null
              ? const Icon(Icons.local_printshop_rounded)
              : const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
        ),
        if (selected)
          IconButton(
            onPressed: onCopySelected,
            tooltip: 'Kopieren',
            icon: const Icon(Icons.copy_rounded),
          ),
        if (selected && controller.movable)
          IconButton(
            onPressed: onMoveSelected,
            tooltip: 'Verschieben',
            icon: const Icon(Icons.drive_file_move_outlined),
          ),
      ],
    );
  }
}
