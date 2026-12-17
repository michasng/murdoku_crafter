import 'package:material_ui/material_ui.dart';

import '../persistence/index.dart';
import 'card_layout.dart';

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
    final summary = ListTile(title: Text(puzzle.name));
    final actionBar = Wrap(
      spacing: 8,
      crossAxisAlignment: .center,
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
    );
    return Card(
      child: Padding(
        padding: cardPadding,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= wideCardLayoutMinimumWidthPixels) {
              return Row(
                children: [
                  Expanded(child: summary),
                  actionBar,
                ],
              );
            }
            return Column(
              crossAxisAlignment: .end,
              children: [
                summary,
                Padding(padding: cardActionBarPadding, child: actionBar),
              ],
            );
          },
        ),
      ),
    );
  }
}
