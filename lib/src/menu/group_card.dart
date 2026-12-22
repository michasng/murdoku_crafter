import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/tile_leading.dart';
import 'card_layout.dart';

const _groupIconSizePixels = 32.0;
const _menuItemSpacingPixels = 12.0;

enum GroupAction { rename, delete }

class GroupCard extends StatelessWidget {
  const GroupCard({
    super.key,
    required this.group,
    required this.puzzleCount,
    required this.index,
    required this.onOpen,
    required this.onActionSelected,
  });

  final PuzzleGroup group;

  final int puzzleCount;

  final int index;

  final VoidCallback onOpen;

  final ValueChanged<GroupAction> onActionSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final empty = puzzleCount == 0;
    final deleteRow = Row(
      mainAxisSize: .min,
      spacing: _menuItemSpacingPixels,
      children: [
        Icon(
          Icons.delete_outline_rounded,
          color: empty ? colorScheme.error : null,
        ),
        Flexible(
          child: Text(
            'Löschen',
            style: TextStyle(color: empty ? colorScheme.error : null),
          ),
        ),
      ],
    );
    return Card(
      child: Padding(
        padding: cardPadding,
        child: Row(
          children: [
            ReorderableDragStartListener(
              index: index,
              child: const Tooltip(
                message: 'Verschieben',
                child: Icon(Icons.drag_handle),
              ),
            ),
            Expanded(
              child: ListTile(
                leading: const TileLeading(
                  child: Icon(
                    Icons.folder_outlined,
                    size: _groupIconSizePixels,
                  ),
                ),
                title: Text(group.name, style: puzzleCardTitleTextStyle),
                subtitle: Text('$puzzleCount Rätsel'),
                onTap: onOpen,
              ),
            ),
            PopupMenuButton<GroupAction>(
              tooltip: 'Weitere Aktionen',
              icon: const Icon(Icons.more_vert),
              onSelected: onActionSelected,
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: .rename,
                  child: Row(
                    mainAxisSize: .min,
                    spacing: _menuItemSpacingPixels,
                    children: [
                      Icon(Icons.edit_rounded),
                      Flexible(child: Text('Umbenennen')),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: .delete,
                  enabled: empty,
                  child: empty
                      ? deleteRow
                      : Tooltip(
                          message: 'Nur leere Gruppen können gelöscht werden',
                          child: deleteRow,
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
