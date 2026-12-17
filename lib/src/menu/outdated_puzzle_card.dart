import 'package:material_ui/material_ui.dart';

import '../persistence/index.dart';
import 'status_badge.dart';

enum OutdatedPuzzleAction {
  // Offered only when a migration path exists.
  upgrade,

  delete,
}

class OutdatedPuzzleCard extends StatelessWidget {
  const OutdatedPuzzleCard({
    super.key,
    required this.puzzle,
    required this.onActionSelected,
  });

  final OutdatedPuzzle puzzle;

  final ValueChanged<OutdatedPuzzleAction> onActionSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        title: Text(puzzle.name),
        subtitle: StatusBadge(
          label: 'veraltet',
          backgroundColor: colorScheme.surfaceContainerHighest,
          foregroundColor: colorScheme.onSurfaceVariant,
        ),
        trailing: PopupMenuButton<OutdatedPuzzleAction>(
          tooltip: 'Veraltetes Rätsel Aktionen',
          onSelected: onActionSelected,
          itemBuilder: (context) => [
            if (puzzle.upgradeable)
              const PopupMenuItem(value: .upgrade, child: Text('Upgrade')),
            const PopupMenuItem(value: .delete, child: Text('Löschen')),
          ],
        ),
      ),
    );
  }
}
