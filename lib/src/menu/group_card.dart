import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/tile_leading.dart';
import 'card_layout.dart';
import 'menu_card_drag_handle.dart';
import 'menu_item_label.dart';

const _groupIconSizePixels = 32.0;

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
    final deleteLabel = MenuItemLabel(
      icon: Icons.delete_outline_rounded,
      label: 'Löschen',
      foregroundColor: empty ? colorScheme.error : null,
    );
    return Card(
      child: Padding(
        padding: cardPadding,
        child: Row(
          children: [
            MenuCardDragHandle(index: index),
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
                  child: MenuItemLabel(
                    icon: Icons.edit_rounded,
                    label: 'Umbenennen',
                  ),
                ),
                PopupMenuItem(
                  value: .delete,
                  enabled: empty,
                  child: empty
                      ? deleteLabel
                      : Tooltip(
                          message: 'Nur leere Gruppen können gelöscht werden',
                          child: deleteLabel,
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
