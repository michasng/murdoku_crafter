import 'package:material_ui/material_ui.dart';

import '../persistence/index.dart';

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
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (puzzle.upgradeable)
              FilledButton(
                onPressed: () => onActionSelected(.upgrade),
                child: const Text('Aktualisieren'),
              ),
            IconButton(
              onPressed: () => onActionSelected(.delete),
              tooltip: 'Löschen',
              color: colorScheme.error,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
