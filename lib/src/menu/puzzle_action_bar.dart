import 'package:material_ui/material_ui.dart';

import 'puzzle_action.dart';

const _spacingPixels = 8.0;
const _menuItemSpacingPixels = 12.0;

class PuzzleActionBar extends StatelessWidget {
  const PuzzleActionBar({
    super.key,
    required this.valid,
    required this.onSelected,
    this.grouped = false,
    this.groupTargetsAvailable = false,
  });

  final bool valid;

  final bool grouped;

  final bool groupTargetsAvailable;

  final ValueChanged<PuzzleAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: _spacingPixels,
      crossAxisAlignment: .center,
      children: [
        FilledButton.icon(
          onPressed: valid ? () => onSelected(.play) : null,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Spielen'),
        ),
        FilledButton.tonalIcon(
          onPressed: () => onSelected(.edit),
          icon: const Icon(Icons.edit_rounded),
          label: const Text('Bearbeiten'),
        ),
        PopupMenuButton<PuzzleAction>(
          tooltip: 'Weitere Aktionen',
          icon: const Icon(Icons.more_vert),
          onSelected: onSelected,
          itemBuilder: (context) => [
            _menuItem(
              action: .settings,
              icon: Icons.settings_rounded,
              label: 'Einstellungen',
            ),
            _menuItem(
              action: .duplicate,
              icon: Icons.copy_rounded,
              label: 'Duplizieren',
            ),
            if (groupTargetsAvailable)
              _menuItem(
                action: .moveToGroup,
                icon: Icons.drive_file_move_outlined,
                label: grouped ? 'Gruppe wechseln' : 'In Gruppe verschieben',
              ),
            if (grouped)
              _menuItem(
                action: .removeFromGroup,
                icon: Icons.logout_rounded,
                label: 'Aus Gruppe entfernen',
              ),
            _menuItem(
              action: .download,
              icon: Icons.download_rounded,
              label: 'Herunterladen',
            ),
            _menuItem(
              action: .delete,
              icon: Icons.delete_outline_rounded,
              label: 'Löschen',
              foregroundColor: colorScheme.error,
            ),
          ],
        ),
      ],
    );
  }

  PopupMenuItem<PuzzleAction> _menuItem({
    required PuzzleAction action,
    required IconData icon,
    required String label,
    Color? foregroundColor,
  }) => PopupMenuItem(
    value: action,
    child: Row(
      mainAxisSize: .min,
      spacing: _menuItemSpacingPixels,
      children: [
        Icon(icon, color: foregroundColor),
        Flexible(
          child: Text(label, style: TextStyle(color: foregroundColor)),
        ),
      ],
    ),
  );
}
