import 'package:material_ui/material_ui.dart';

import 'puzzle_menu_controller.dart';

const _spinnerSizePixels = 20.0;
const _spinnerStrokeWidthPixels = 2.0;
const _spacingPixels = 8.0;

class SelectionActionBar extends StatelessWidget {
  const SelectionActionBar({
    super.key,
    required this.controller,
    required this.grouped,
    required this.onPrintSelected,
    required this.onMoveSelectedToGroup,
    this.onUngroupSelected,
  });

  final PuzzleMenuController controller;

  final bool grouped;

  final VoidCallback onPrintSelected;

  final VoidCallback onMoveSelectedToGroup;

  final VoidCallback? onUngroupSelected;

  @override
  Widget build(BuildContext context) {
    final progress = controller.printProgress;
    final selected = controller.selectedPuzzleIds.isNotEmpty;
    return Row(
      mainAxisSize: .min,
      spacing: _spacingPixels,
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
                  dimension: _spinnerSizePixels,
                  child: CircularProgressIndicator(
                    strokeWidth: _spinnerStrokeWidthPixels,
                  ),
                ),
        ),
        if (selected && controller.moveTargetGroups.isNotEmpty)
          IconButton(
            onPressed: onMoveSelectedToGroup,
            tooltip: grouped ? 'Gruppe wechseln' : 'In Gruppe verschieben',
            icon: const Icon(Icons.drive_file_move_outlined),
          ),
        if (selected && onUngroupSelected != null)
          IconButton(
            onPressed: onUngroupSelected,
            tooltip: 'Aus Gruppe entfernen',
            icon: const Icon(Icons.logout_rounded),
          ),
      ],
    );
  }
}
